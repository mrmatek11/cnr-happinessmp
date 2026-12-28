#!/usr/bin/env python3
"""Testy CnR. Wymaga: pip install lupa"""
import re
import sqlite3
import sys
import urllib.request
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


def definitions():
    path = root / "tests" / "hmp-definitions.lua"
    if not path.exists():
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
    tables = "Game|Events|Chat|Player|Database|Thread|System|Console|Timer|Text|WebUI"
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
    lua = lua55.LuaRuntime()
    lua.globals().ROOT = str(root)
    lua.globals().DEFS = defs and str(defs)
    db = sqlite3.connect(":memory:")
    db.row_factory = sqlite3.Row

    def execute(sql, params):
        with db:
            return db.execute(sql, list(params.values()) if params else [])

    lua.globals().SQL_execute = lambda sql, params: execute(sql, params).rowcount
    lua.globals().SQL_insert = lambda sql, params: execute(sql, params).lastrowid
    lua.globals().SQL_select = lambda sql, params: lua.table_from(
        [lua.table_from(dict(row)) for row in execute(sql, params).fetchall()])
    dofile = lua.eval("dofile")
    dofile(str(root / "tests" / "mock.lua"))
    dofile(str(path))


defs = definitions()
for f in sorted([*root.glob("resources/**/*.lua"), *root.glob("tests/**/*.lua")]):
    run(f"syntax {f.relative_to(root)}", lambda: syntax(f))
if defs:
    for f in sorted(root.glob("resources/**/*.lua")):
        run(f"api {f.relative_to(root)}", lambda: api(f))
for f in sorted(root.glob("tests/test_*.lua")):
    if f.name == "test_client.lua" and not defs:
        continue
    run(f"test {f.relative_to(root)}", lambda: test(f))

sys.exit(1 if failed else 0)
