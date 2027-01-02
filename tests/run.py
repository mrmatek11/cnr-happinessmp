#!/usr/bin/env python3
"""Testy CnR. Wymaga: pip install lupa"""
import subprocess
import re
import sqlite3
import sys
import tempfile
import urllib.request
from contextlib import chdir, closing
from pathlib import Path

from lupa import lua55

root = Path(__file__).resolve().parents[1]
failed = 0


def run(label, fn):
    global failed
    try:
        fn()
    except Exception as e:
        failed += 1
        print(f"FAIL {label}: {e}")
    else:
        print(f"ok   {label}")


def syntax(path):
    check = lua55.LuaRuntime().eval("function(s, n) local f, e = load(s, n) return e end")
    err = check(path.read_text(encoding="utf-8"), "@" + str(path))
    if err:
        raise SyntaxError(err)


def packed():
    """Plik spoza meta.xml działa w testach, a w grze go nie ma."""
    for folder in root.glob("resources/*/meta.xml"):
        listed = re.findall(r'src="([^"]+)"', folder.read_text(encoding="utf-8"))
        page = folder.parent / "ui"
        used = {f"ui/{name}" for html in page.glob("*.html") for name in [html.name, *re.findall(r'(?:src|href)="([^"]+)"', html.read_text(encoding="utf-8"))]}
        lua = {p.relative_to(folder.parent).as_posix() for p in folder.parent.rglob("*.lua")}
        wrong = (used | lua) - set(listed) | {name for name in listed if not (folder.parent / name).is_file()}
        assert len(listed) == len(set(listed)) and not wrong, sorted(wrong)


def definitions():
    path = root / "tests" / "hmp-definitions.lua"
    if not path.exists():
        if "--offline" in sys.argv:
            print("SKIP API i atrapy klienta bez lokalnych definicji HappinessMP")
            return None
        try:
            url = "https://happinessmp.net/definitions/hmp-definitions.lua"
            request = urllib.request.Request(url, headers={"User-Agent": "lua-tests"})  # domyślny UA dostaje 403
            data = urllib.request.urlopen(request, timeout=30).read()
            if b"Game = {" not in data:
                raise ValueError("to nie jest plik definicji")
            path.write_bytes(data)
        except Exception as e:
            print(f"SKIP sprawdzanie API i test_client: brak {path.name}, pobranie nieudane ({e})")
            return None
    return path


def api_sides(path):
    """{"Tabela.funkcja": "Client" | "Server" | "Shared"}; natywy Game nie mają opisu i są klienckie."""
    sides, table, side = {}, None, None
    for line in path.read_text(encoding="utf-8").splitlines():
        if m := re.match(r"(\w+) = \{", line):
            table = m[1]
        elif m := re.match(r"---(Client|Server|Shared) - ", line):
            side = m[1]
        elif m := re.match(r"(\w+) = function", line):
            sides[f"{table}.{m[1]}"] = "Client" if table == "Game" else side
            side = None
    return sides


def api(path):
    sides = api_sides(defs)
    where = path.relative_to(root / "resources").parts[1]  # client, server, shared
    allowed = {"client": {"Client", "Shared"}, "server": {"Server", "Shared"}, "shared": {"Shared"}}[where]
    # bez napisów i komentarzy
    code = re.sub(r""""(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|--\[\[.*?\]\]|--[^\n]*""", '""',
                  path.read_text(encoding="utf-8"), flags=re.S)
    bad = []
    tables = "Game|Events|Chat|Player|Database|Thread|System|Console|Timer|Text|WebUI|HTTP|JSON"
    for name in sorted({f"{t}.{f}" for t, f in re.findall(rf"(?<![\w.:])({tables})\s*[.:]\s*(\w+)", code)}):
        if name not in sides:
            bad.append(f"{name}: nie ma w definicjach")
        elif sides[name] not in allowed:
            bad.append(f"{name}: {sides[name]}, a plik jest w {where}/")
    for word in sorted(set(re.findall(r"(?<![\w.:])(coroutine|require|package|dofile|loadfile)\b", code))):
        bad.append(f"{word}: nie istnieje w HappinessMP")
    if bad:
        raise AssertionError("; ".join(bad))


def test(path):
    starts = {"test_company.lua": 2, "test_pay_restart.lua": 3}.get(path.name)
    if starts:
        with tempfile.TemporaryDirectory(dir=root) as folder:
            for _ in range(starts):  # kolejne uruchomienia nad tą samą bazą
                run_lua(path, Path(folder) / "cnr.db")
        return
    if path.name != "test_backup.lua":
        return run_lua(path, ":memory:")

    with tempfile.TemporaryDirectory(dir=root) as folder, chdir(folder):
        run_lua(path, "cnr.db")
        for day, expected in [("01", 100), ("02", 200), ("03-1", 200), ("05", 200)]:
            with closing(sqlite3.connect(f"cnr-2026-01-{day}.db")) as copy:
                assert copy.execute("PRAGMA integrity_check").fetchone() == ("ok",)
                assert copy.execute("SELECT money FROM accounts").fetchone() == (expected,)


def run_lua(path, database):
    lua = lua55.LuaRuntime()
    lua.globals().ROOT = str(root)
    lua.globals().DEFS = defs and str(defs)
    db = sqlite3.connect(database, isolation_level=None)
    db.row_factory = sqlite3.Row

    def execute(sql, params):
        # SQLite w HappinessMP zatwierdza pojedyncze zapytania poza BEGIN/COMMIT.
        return db.execute(sql, list(params.values()) if params else [])

    # sqlite3 zwraca -1 dla VACUUM, API serwera liczy zmienione wiersze.
    lua.globals().SQL_execute = lambda sql, params: max(0, execute(sql, params).rowcount)
    lua.globals().SQL_insert = lambda sql, params: execute(sql, params).lastrowid
    lua.globals().SQL_select = lambda sql, params: lua.table_from(
        [lua.table_from(dict(row)) for row in execute(sql, params).fetchall()])
    dofile = lua.eval("dofile")
    dofile(str(root / "tests" / "mock.lua"))
    try:
        dofile(str(path))
    finally:
        db.close()


defs = definitions()
if not defs and "--strict" in sys.argv:
    sys.exit("Brak definicji HappinessMP. Pełny test wymaga tests/hmp-definitions.lua.")
# Każdy scenariusz dostaje osobny proces z własnym środowiskiem Lupa.
if "--case" in sys.argv:
    test(Path(sys.argv[sys.argv.index("--case") + 1]))
    sys.exit(0)

for f in sorted([*root.glob("resources/**/*.lua"), *root.glob("tests/**/*.lua")]):
    run(f"syntax {f.relative_to(root)}", lambda: syntax(f))
run("meta.xml", packed)
if defs:
    for f in sorted(root.glob("resources/**/*.lua")):
        run(f"api {f.relative_to(root)}", lambda: api(f))
for f in sorted(root.glob("tests/test_*.lua")):
    if f.name == "test_client.lua" and not defs:
        continue
    run(f"test {f.relative_to(root)}", lambda: subprocess.run([sys.executable, __file__, "--offline", "--case", str(f)], check=True))

sys.exit(1 if failed else 0)
