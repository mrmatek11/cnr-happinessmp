"""Run from the repo with Python and lupa to refresh the dealership."""
import json
from html import escape
from pathlib import Path

from lupa import lua55

ROOT = Path(__file__).resolve().parents[1]
SITE = ROOT / "strona"


def catalogue():
    lua = lua55.LuaRuntime()
    lua.execute("CnR = { addTexts = function(t) labels = t end }")
    for filename in ("config.lua", "text_ui.lua"):
        lua.execute((ROOT / "resources/cnr/shared" / filename).read_text(encoding="utf-8"))
    g = lua.globals()
    cars = [
        dict(name=g.labels["item_" + key].en, group=c.group, level=c.level, price=c.price)
        for key, c in g.Config.cars.items()
    ]
    return sorted(cars, key=lambda car: (car["price"], car["name"]))


def outputs():
    cars = catalogue()
    yield SITE / "auta.json", json.dumps(cars, ensure_ascii=False, indent=2) + "\n"
    # Keep a complete English table for browsers without JS or fetch.
    index = SITE / "index.html"
    start, body = index.read_text(encoding="utf-8").split("<tbody>")
    _, end = body.split("</tbody>")
    rows = "".join(
        f'<tr><td>{escape(c["name"])}</td><td>{c["group"].title()}</td>'
        f'<td>{c["level"]}</td><td>${c["price"]:,}</td></tr>\n'
        for c in cars
    )
    yield index, start + "<tbody>\n" + rows + "</tbody>" + end


if __name__ == "__main__":
    for path, content in outputs():
        path.write_text(content, encoding="utf-8", newline="\n")
