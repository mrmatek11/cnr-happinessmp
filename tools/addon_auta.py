"""Składa addon cnr_auta z paczki "First Degree" (https://www.nexusmods.com/gta4/mods/1025).

    python tools/addon_auta.py ROZPAKOWANA_PACZKA "FOLDER GTA IV" ADDONY [--second]

Modeli nie ma w repozytorium: paczki nie wolno wrzucać na inne strony. Autorem wybranych aut jest Thundersmacker,
który pozwala ich używać pod warunkiem podania autora.
Spis pliku .img jest zaszyfrowany tak jak w grze; klucz pochodzi z zainstalowanej gry i nigdzie się nie zapisuje.
Potrzebuje programu openssl (jest w Git Bash).
"""
import hashlib, re, shutil, struct, subprocess, sys, zlib
from pathlib import Path

NAME = "cnr_auta"
CARS = ["issi", "sultan2", "elegy2", "phoenix", "gauntlet", "yosemite2", "comet2", "turismo2", "torero", "cheetah1",
        "panto", "asea", "tornado", "picador", "boor", "rocoto", "baller", "kanjo",
        "kuruma", "elegy", "remus", "z190", "rt3000", "felon", "vacca", "adder",
        "asterope", "glendale", "schwarzer", "ninef", "carbonizzare", "jb700", "typhoon"]
KEY_SHA1 = "dea375ef1e6ef2223a1221c2c575c47bf17efa5e"
MAGIC = 0xA94E2A52


def find_key(game):
    for exe in sorted(game.rglob("*.exe")):
        data = exe.read_bytes()
        for i in range(0, len(data) - 31, 4):
            if hashlib.sha1(data[i:i + 32]).hexdigest() == KEY_SHA1:
                return data[i:i + 32].hex()
    sys.exit(f"Nie ma klucza w {game}")


def decrypt(data, key):
    end = len(data) & ~15
    head = data[:end]
    for _ in range(16):
        head = subprocess.run(["openssl", "enc", "-d", "-aes-256-ecb", "-nopad", "-K", key],
                              input=head, capture_output=True, check=True).stdout
    return head + data[end:]


def read_img(path, game, cars):
    """nazwa pliku małymi literami -> zawartość"""
    with open(path, "rb") as f:
        head, key = f.read(20), None
        if struct.unpack_from("<I", head)[0] != MAGIC:
            key = find_key(game)
            head = decrypt(head, key)
        magic, version, count, size = struct.unpack_from("<4I", head)
        assert magic == MAGIC and version == 3, "to nie jest IMG z GTA IV"
        table = f.read(size)
        table = decrypt(table, key) if key else table
        names = table[16 * count:].split(b"\0")
        files = {}
        for i in range(count):
            _, _, offset, blocks, flags = struct.unpack_from("<IIIHH", table, 16 * i)
            name = names[i].decode().lower()
            if name.rsplit(".", 1)[0] in cars:
                f.seek(offset * 2048)
                files[name] = f.read(blocks * 2048 - (flags & 0x7FF)) # flags: ile bajtów ostatniego bloku jest puste
        return files


def whole(data):
    """czy zasób gry rozpakowuje się bez błędu do rozmiaru z nagłówka; w paczce kilka plików jest uszkodzonych"""
    flags = struct.unpack_from("<I", data, 8)[0]
    size = sum(((flags >> at) & 0x7FF) << (((flags >> at + 11) & 15) + 8) for at in (0, 15))
    try:
        return data[:3] == b"RSC" and len(zlib.decompress(data[12:])) == size
    except zlib.error:
        return False


def rows(path):
    """(sekcja, pierwsze pole, wiersz) bez komentarzy"""
    section = ""
    for line in path.read_text("latin-1").splitlines():
        line = line.strip()
        if not line or line[0] in "#;":
            continue
        if re.fullmatch(r"[a-z]+\d?", line):
            section = line
        else:
            yield section, re.split(r"[,\s]", line, maxsplit=1)[0], line


def main(pack, game, out, second=False):
    name = "cnr_auta2" if second else NAME
    cars = CARS[26:] if second else CARS[:26]
    update = pack / "Drag and Drop/update"
    data, addon = update / "common/data", out / name
    files = read_img(update / "pc/models/cdimages/fdvap_vehicles.img", game, cars)
    missing = [c for c in cars if f"{c}.wft" not in files or f"{c}.wtd" not in files]
    assert not missing, missing
    broken = [name for name, content in files.items() if not whole(content)]
    assert not broken, f"uszkodzone w paczce: {broken}"

    ide = {name.lower(): line for section, name, line in rows(data / "fdvap_vehicles.ide") if section == "cars"}
    handling = {name.upper(): line for _, name, line in rows(data / "fdvap_handling.dat") if name[0] not in "%!$"}
    colours = {name.lower(): (section, line) for section, name, line in rows(data / "fdvap_carcols.dat")}

    shutil.rmtree(addon, ignore_errors=True)
    (addon / "stream").mkdir(parents=True)

    def write(name, lines):
        (addon / name).write_text("\n".join(lines) + "\n", "latin-1", newline="\r\n")

    write("items.ide", ["cars", *(ide[c] for c in cars), "end"])
    drives = [re.split(r"\s*,\s*", ide[c])[3].upper() for c in cars]
    write("handling.dat", [handling[d] for d in drives if d in handling]) # reszta jeździ jak auto z gry, np. Glendale jak Marbella
    sections = [[s, *(colours[c][1] for c in cars if colours[c][0] == s), "end"] for s in sorted({colours[c][0] for c in cars})]
    write("carcols.dat", [line for s in sections for line in s])
    write("content.dat", [f"IDE addons:/{name}/items.ide", f"HANDLING addons:/{name}/handling.dat", f"CARCOLS addons:/{name}/carcols.dat"])
    write("meta.xml", ["<meta>", '  <file type="content" src="content.dat"/>', '  <file src="items.ide"/>',
                       '  <file src="handling.dat"/>', '  <file src="carcols.dat"/>', '  <stream src="*"/>', "</meta>"])
    write("AUTORZY.txt", ["Original mods made by Thundersmacker: https://gtaforums.com/topic/844874-thundersmackers-workshop/",
                          "Pack: First Degree 181 Vehicle Addon Pack by DrShagz and danieldraken, based on Feoby's mod.",
                          "https://www.nexusmods.com/gta4/mods/1025"])
    for name, content in files.items():
        (addon / "stream" / name).write_bytes(content)
    print(addon, len(files), "plików modeli,", round(sum(map(len, files.values())) / 1e6, 1), "MB")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:4]), second="--second" in sys.argv[4:])
