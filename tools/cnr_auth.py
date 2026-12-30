"""Lokalny proces Argon2id. Uruchom w katalogu serwera przed HappinessMP."""
import hmac
import os
import re
import secrets
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

from argon2 import PasswordHasher, Type
from argon2.exceptions import VerifyMismatchError

HASHER = PasswordHasher(time_cost=3, memory_cost=65536, parallelism=1, type=Type.ID)
KEY = Path("cnr-auth.key")


def process(body):
    """Wejście to skrót z solą, opcjonalnie także poprzedni zapis Argon2id."""
    digest, _, stored = body.partition(" ")
    if not re.fullmatch("[0-9a-f]{64}", digest):
        raise ValueError
    if stored:
        if not stored.startswith("$argon2id$"):
            raise ValueError
        try:
            HASHER.verify(stored, digest)
        except VerifyMismatchError:
            return "wrong"
        if not HASHER.check_needs_rehash(stored):
            return "ok"
    return HASHER.hash(digest)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass  # bez logowania danych żądania

    def do_POST(self):
        if self.path not in ("/v1", "/token") or not hmac.compare_digest(
            self.headers.get("X-CnR-Key", "").encode(), self.server.key
        ):
            self.send_error(403)
            return
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if self.path == "/token" and size == 1:
                self.rfile.read(size)
                result = secrets.token_hex(32).encode("ascii")
            elif self.path == "/v1" and 64 <= size <= 320:
                result = process(self.rfile.read(size).decode("ascii")).encode("ascii")
            else:
                raise ValueError
        except Exception:
            self.send_error(400)
            return
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(result)))
        self.end_headers()
        self.wfile.write(result)


class LocalServer(HTTPServer):
    # Jedno obliczenie naraz ogranicza zużycie pamięci do jednego bloku Argon2.
    request_queue_size = 32

    def get_request(self):
        connection, address = super().get_request()
        connection.settimeout(3)
        return connection, address


def main():
    if not Path("settings.xml").is_file():
        raise SystemExit("Uruchom w folderze serwera obok settings.xml.")
    with LocalServer(("127.0.0.1", 19471), Handler) as server:
        if not KEY.exists():
            with os.fdopen(os.open(KEY, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600), "w") as f:
                f.write(secrets.token_hex(32))
        server.key = KEY.read_bytes().strip()
        if not re.fullmatch(b"[0-9a-f]{64}", server.key):
            raise SystemExit("Niepoprawny plik cnr-auth.key")
        print("CnR Argon2id działa na 127.0.0.1:19471. Możesz włączyć serwer.", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
