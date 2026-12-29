"""Składa addon cnr_hud: układ, kolory i pierścień radaru dla prawdziwego HUD-u GTA IV.

    uv run --no-project --with pillow python tools/addon_hud.py "FOLDER GTA IV" ADDONY

Bierze pliki z zainstalowanej gry i zmienia w nich tylko to, co niżej. Gotowego addonu nie ma w repozytorium,
bo hud.wtd zawiera też grafiki Rockstar.
"""
import io, re, struct, sys, zlib
from pathlib import Path
from PIL import Image, ImageDraw

NAME = "cnr_hud"
SMOOTH = 4 # rysujemy tyle razy większe i zmniejszamy

# nazwa z hud.dat -> (pozycja, rozmiar, kolor, krycie); None = bez zmian. Tylko sekcja [HD].
LAYOUT = {
    "HUD_WANTED_FRONT": (None, None, "HUD_COLOUR_WHITE", None),
    "HUD_WANTED_BACK": (None, None, None, 110),
    "HUD_CASH": (None, None, "HUD_COLOUR_GREENLIGHT", None),
    "HUD_MP_CASH": (None, None, "HUD_COLOUR_GREENLIGHT", None),
    "HUD_WEAPON_ICON": (None, "0.128,0.096", None, 235),
    "HUD_AREA_NAME": (None, "0.320,0.500", "HUD_COLOUR_WHITE", None),
    "HUD_STREET_NAME": (None, "0.280,0.440", "HUD_COLOUR_MENU_GREY_LIGHT", None),
    "HUD_VEHICLE_NAME": (None, "0.320,0.500", "HUD_COLOUR_ORANGELIGHT", None),
}
# Epizod maluje HUD na różowo i fioletowo. U nas biel, zieleń kasy i jeden bursztynowy akcent.
COLOURS = {
    "HUD_COLOUR_YELLOW": (255, 177, 62), "HUD_COLOUR_YELLOWLIGHT": (255, 177, 62),
    "HUD_COLOUR_ORANGELIGHT": (255, 200, 120), "HUD_COLOUR_GREENLIGHT": (134, 209, 116),
    "HUD_COLOUR_PURPLE": (173, 179, 189), "HUD_COLOUR_PURPLELIGHT": (210, 214, 220),
    "HUD_COLOUR_RADAR_HEALTH": (134, 209, 116), "HUD_COLOUR_RADAR_ARMOUR": (111, 178, 255),
    "HUD_COLOUR_RADAR_DAMAGE": (226, 72, 58),
}


def hd_only(text, change):
    """zmienia tylko część od [HD] do [CRT]"""
    head, crt, tail = text.partition("[CRT]")
    return change(head) + crt + tail


def layout(text):
    def change(part):
        for name, (pos, size, colour, alpha) in LAYOUT.items():
            row = re.compile(rf"^({name}\s+)([\d.,-]+)(\s+)([\d.,-]+)(\s+)(HUD_COLOUR_\w+)(\s+)(\d+)", re.M)
            part, n = row.subn(lambda m: "".join([m[1], pos or m[2], m[3], size or m[4], m[5], colour or m[6], m[7], str(alpha or m[8])]), part)
            assert n == 1, name
        return part
    return hd_only(text, change)


def colours(text):
    def change(part):
        for name, rgb in COLOURS.items():
            part, n = re.subn(rf"^{name}\s.*$", name + "\t\t" + "\t".join(map(str, rgb)), part, flags=re.M)
            assert n == 1, name
        return part
    return hd_only(text, change)


def ring(size, draw):
    image = Image.new("RGBA", (size * SMOOTH, size * SMOOTH), (0, 0, 0, 0))
    def circle(radius, width, colour):
        c, r, w = size * SMOOTH / 2, radius * SMOOTH, width * SMOOTH
        ImageDraw.Draw(image).ellipse((c - r, c - r, c + r, c + r), outline=colour if w else None, width=int(w), fill=None if w else colour)
    draw(circle)
    return image.resize((size, size), Image.LANCZOS)


def back(circle): # tło pod mapą i tor, po którym gra maluje zdrowie i pancerz
    circle(126, 0, (10, 13, 18, 150))
    circle(126, 17, (10, 13, 18, 215))


def front(circle): # dwa cienkie obrysy toru
    circle(126, 3, (6, 8, 11, 255))
    circle(112, 3, (6, 8, 11, 255))


def offset(value):
    return value & 0x0FFFFFFF


def texture(raw, cpu, name, image):
    """podmienia piksele jednej tekstury DXT5, bez zmiany rozmiaru"""
    def u32(at): return struct.unpack_from("<I", raw, at)[0]
    table, count = offset(u32(0x18)), struct.unpack_from("<H", raw, 0x1C)[0]
    for i in range(count):
        t = offset(u32(table + 4 * i))
        at = offset(u32(t + 0x14))
        if raw[at:raw.index(0, at)].decode().lower().split("/")[-1] != name:
            continue
        size = struct.unpack_from("<2H", raw, t + 0x1C)
        assert size == image.size and raw[t + 0x20:t + 0x24] == b"DXT5" and raw[t + 0x27] == 1, name
        out = io.BytesIO()
        image.save(out, "DDS", pixel_format="DXT5")
        pixels = out.getvalue()[128:128 + size[0] * size[1]]
        start = cpu + offset(u32(t + 0x48))
        raw[start:start + len(pixels)] = pixels
        return
    sys.exit(f"nie ma tekstury {name}")


def textures(data):
    flags = struct.unpack_from("<I", data, 8)[0]
    cpu = (flags & 0x7FF) << (((flags >> 11) & 15) + 8)
    raw = bytearray(zlib.decompress(data[12:]))
    size = len(raw)
    texture(raw, cpu, "radarringback.dds", ring(256, back))
    texture(raw, cpu, "radarringfront.dds", ring(256, front))
    assert len(raw) == size
    return data[:12] + zlib.compress(bytes(raw), 9)


def main(game, out):
    data, addon = game / "TBoGT/common/data", out / NAME
    addon.mkdir(parents=True, exist_ok=True)
    def write(name, text):
        (addon / name).write_text(text.replace("\r\n", "\n"), "latin-1", newline="\r\n")
    write("hud.dat", layout((data / "hud.dat").read_text("latin-1")))
    write("hudcolor.dat", colours((data / "hudColor.dat").read_text("latin-1")))
    (addon / "hud.wtd").write_bytes(textures((game / "TBoGT/pc/textures/hud.wtd").read_bytes()))
    write("content.dat", f"HUDDAT addons:/{NAME}/hud.dat\nHUDCOLOR addons:/{NAME}/hudcolor.dat\nHUDTXD addons:/{NAME}/hud.wtd\n")
    write("meta.xml", '<meta>\n  <file type="content" src="content.dat"/>\n  <file src="hud.dat"/>\n  <file src="hudcolor.dat"/>\n  <file src="hud.wtd"/>\n</meta>\n')
    print(addon, sum(f.stat().st_size for f in addon.iterdir()) // 1000, "KB")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:3]))
