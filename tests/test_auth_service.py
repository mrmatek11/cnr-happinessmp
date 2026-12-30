"""Test lokalnej usługi z prawdziwym Argon2id i losowym portem."""
import hashlib
import http.client
import secrets
import threading
import unittest

from tools.cnr_auth import Handler, LocalServer


class AuthTest(unittest.TestCase):
    def test_hash_and_verify(self):
        with LocalServer(("127.0.0.1", 0), Handler) as server:
            server.key = secrets.token_hex(32).encode()
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()

            def request(body, status=200, path="/v1"):
                conn = http.client.HTTPConnection(*server.server_address, timeout=10)
                headers = {"X-CnR-Key": server.key} if status != 403 else {}
                try:
                    conn.request("POST", path, body, headers)
                    response = conn.getresponse()
                    self.assertEqual(response.status, status)
                    return response.read().decode()
                finally:
                    conn.close()

            try:
                digest = hashlib.sha256(b"example").hexdigest()
                request(digest, 403)
                request("invalid", 400)
                token = request("1", path="/token")
                self.assertRegex(token, "^[0-9a-f]{64}$")
                self.assertNotEqual(token, request("1", path="/token"))
                request("1", 403, "/token")
                stored = request(digest)
                self.assertTrue(stored.startswith("$argon2id$"))
                self.assertEqual(request(digest + " " + stored), "ok")
                self.assertEqual(request("0" * 64 + " " + stored), "wrong")
            finally:
                server.shutdown()
                thread.join()
