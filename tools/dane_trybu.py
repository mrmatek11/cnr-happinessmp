#!/usr/bin/env python3
"""Tworzy docs/DANE-TRYBU.md z configu. Uruchom po każdej zmianie miejsc, strojów, aut lub broni.
Wymaga: pip install lupa"""
import re
from pathlib import Path

from lupa import lua55

root = Path(__file__).resolve().parents[1]
shared = root / "resources/cnr/shared"
source = (shared / "config.lua").read_text(encoding="utf-8")
lua = lua55.LuaRuntime()
lua.execute(source)
lua.execute("CnR = { addTexts = function(t) TEXTS = t end }")
lua.execute((shared / "text_ui.lua").read_text(encoding="utf-8"))
C, texts = lua.globals().Config, lua.globals().TEXTS
base_game = {name.upper() for name in re.findall(r"`(\w+)` \| `0x", "".join(
    re.findall(r"(?s)\n### (?:GTA IV|The Ballad of Gay Tony) .*?(?=\n### |\Z)", (root / "docs/MODELE.md").read_text(encoding="utf-8"))))}
assert len(base_game) > 500, "docs/MODELE.md: nie znaleziono listy modeli GTA IV i TBoGT"
addon = set()


def joaat(name):
    h = 0
    for c in name.lower().encode():
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    return (h + (h << 15)) & 0xFFFFFFFF


assert joaat("M_Y_COP") == 0xF5148AB2


def is_table(v):
    return lua55.lua_type(v) == "table"


def pl(key, default=""):
    return texts[key]["pl"] if texts[key] else default


def model(name):
    if name.upper() not in base_game:
        addon.add(name)
        return f"`{name}` ⚠ | `0x{joaat(name):08X}`"
    return f"`{name}` | `0x{joaat(name):08X}`"


def table(head, rows):
    return "\n".join(["| " + " | ".join(head) + " |", "|" + "---|" * len(head),
                      *("| " + " | ".join(str(c) for c in row) + " |" for row in rows)]) + "\n"


def points(node, path):
    """Wszystkie tabele z x, y, z poza Config.places."""
    if node["x"] and node["y"] and node["z"]:
        yield path, node
    for key, value in sorted(node.items(), key=lambda kv: (isinstance(kv[0], str), kv[0])):
        if is_table(value) and path + "." + str(key) != "Config.places":
            yield from points(value, f"{path}[{key}]" if isinstance(key, int) else f"{path}.{key}")


def models(node, path):
    """Pozostałe pola model (bandyci, start itd.)."""
    for key, value in sorted(node.items(), key=lambda kv: (isinstance(kv[0], str), kv[0])):
        here = f"{path}[{key}]" if isinstance(key, int) else f"{path}.{key}"
        if here in ("Config.skins", "Config.cars", "Config.serviceCars"):
            continue
        if key == "model" and isinstance(value, str):
            yield path, value
        elif is_table(value):
            yield from models(value, here)


places = list(C.places.values())
lines = [line for line in source[source.index("Config.places = {"):].splitlines() if line.strip().startswith("{ kind")]
assert len(lines) == len(places), "każde miejsce musi być w osobnym wierszu configu"
notes = [line.partition("--")[2].strip() for line in lines]
other = {"point": "Punkt zadań", "docks": "Doki", "yard": "Plac ciężarówek", "patient": "Pacjent",
         "wreck": "Kierowca zepsutego auta", "patrol": "Cel patrolu", "witness": "Świadek",
         "taxi": "Taksówka"}


def place_row(i, p):
    rob = C.robbery.kinds[p.kind]
    loot = f"${rob.min}-{rob.max}, {rob.time // 1000} s" + (", tylko zdarzenie" if rob.eventOnly else "") if rob else ""
    return (i, f"{pl('place_' + p.kind, other.get(p.kind, p.kind))} (`{p.kind}`)", f"{p.x}, {p.y}, {p.z}",
            "" if p.heading is None else p.heading, "tak" if p.inside else "", loot, notes[i - 1])


out = ["""# Dane trybu: miejsca, ludzie, auta, bronie

Plik tworzy `python tools/dane_trybu.py` z `resources/cnr/shared/config.lua`. **Nie poprawiaj go ręcznie**: zmień config i uruchom skrypt.

Pełne listy tego, co jest w grze: [MODELE.md](MODELE.md), [NUMERY.md](NUMERY.md), [WNETRZA.md](WNETRZA.md).

## Miejsca

ID to numer na liście `Config.places`. Tym samym numerem posługuje się `/place ID`. **Poprawek zapisanych w grze przez `/place set` tu nie widać**, są w bazie serwera (`place_fixes`). Pokaże je `/place list`. Pozycje pochodzą z plików mapy i nie były jeszcze sprawdzone w grze.
""", table(["ID", "Typ", "x, y, z", "Obrót", "W środku", "Napad", "Opis"],
           [place_row(i, p) for i, p in enumerate(places, 1)]),
       "\n## Stanowiska transportu\n",
       f"Obrys {2*C.trucker.halfLength:g} × {2*C.trucker.halfWidth:g} m, zapas {C.trucker.margin:g} m. "
       "Baza według skanu. Acter i osadzenie modeli NIESPRAWDZONE w grze.\n",
       table(["Dyspozytornia", "Nr", "x, y", "Grunt z", "Obrót"],
             [(name, i, f"{p[1]}, {p[2]}", site.z, p[3] or C.trucker.heading)
              for name, site in (("Baza", C.trucker), ("Acter", C.trucker.yard)) for i, p in site.lane.items()]),
       "\n## Inne punkty w configu\n",
       table(["Gdzie w configu", "x, y, z", "Obrót"],
             [(f"`{path}`", f"{p['x']}, {p['y']}, {p['z']}", p["heading"] or "") for path, p in points(C, "Config")]),
       "\n## Ludzie w miejscach i zadaniach\n\nGra wybiera jeden model z listy, zawsze ten sam dla danego miejsca.\n",
       table(["Typ", "Model", "Numer"], [(pl("place_" + kind, other.get(kind, kind)) + f" (`{kind}`)", model(name))
                                         for kind, names in sorted(C.npc.models.items()) for name in names.values()]),
       "\n## Pozostałe modele\n",
       table(["Gdzie w configu", "Model", "Numer"], [(f"`{path}`", model(name)) for path, name in models(C, "Config")]),
       "\n## Skiny graczy\n\nNumer stroju to pozycja na liście roli.\n"]
for role, title in (("civ", "Cywil"), ("cop", "Policjant"), ("med", "Medyk"), ("mech", "Mechanik")):
    out.append(f"\n### {title}\n")
    out.append(table(["Nr", "Nazwa", "Model", "Numer", "Poziom", "Cena"],
                     [(i, pl("skin_" + s.model), model(s.model), s.level, f"${s.price}")
                      for i, s in C.skins[role].items()]))
out.append("\n## Auta w salonie\n")
out.append(table(["Klucz", "Nazwa", "Model", "Numer", "Grupa", "Poziom", "Cena"],
                 [(f"`{key}`", pl("item_" + key), model(c.model), c.group, c.level, f"${c.price}")
                  for key, c in sorted(C.cars.items(), key=lambda kv: (kv[1].level, kv[1].price, kv[0]))]))
out.append(f"\nNajem od drugiej dostawy kosztuje {C.trucker.rental}% stawki przed premią firmy. "
           "Odzyskanie wraku u dyspozytora: " + ", ".join(
               f"{c.model} ${c.recovery}" for c in sorted(C.cars.values(), key=lambda c: c.price) if c.group == "trucks") + ".\n")
out.append("\n## Auta służbowe\n")
out.append(table(["Rola", "Model", "Numer", "Od poziomu"],
                 [(role, model(c.model), c.level) for role, cars in sorted(C.serviceCars.items()) for c in cars.values()]))
out.append("\n## Auta do kradzieży na eksport\n")
out.append(table(["Model", "Numer"], [(model(name),) for name in C.export.models.values()]))
out.append("\n## Bronie w sklepie\n")
out.append(table(["Klucz", "Nazwa", "Numer w grze", "Amunicja", "Poziom", "Cena"],
                 [(f"`{key}`", pl("item_" + key), w.id, w.ammo, w.level, f"${w.price}")
                  for key, w in sorted(C.weapons.items(), key=lambda kv: (kv[1].level, kv[1].price, kv[0]))]))
if addon:
    out.append(f"""
## ⚠ Modele spoza list GTA IV i TBoGT ({len(addon)})

{", ".join(f"`{name}`" for name in sorted(addon))}

Serwer ma epizod 2 (TBoGT), a dokumentacja HappinessMP nie wymienia ich ani przy GTA IV, ani przy TBoGT. **Mogą się nie wczytać.** W grze wystarczy podejść do sprzedawcy w salonie i wybrać takie auto: jeśli obok menu nic się nie pojawi, a w logu gry jest `Nie wczytano modelu`, trzeba je usunąć albo podmienić. Kupno auta, którego gra nie ma, i tak pobierze pieniądze.
""")
(root / "docs/DANE-TRYBU.md").write_text(re.sub(r"\n{3,}", "\n\n", "\n".join(out)), encoding="utf-8", newline="\r\n")
print(f"docs/DANE-TRYBU.md: {len(places)} miejsc, {len(addon)} modeli spoza list GTA IV i TBoGT")
