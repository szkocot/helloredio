"""Static checks for the native RC1 theme; standard library only."""
from pathlib import Path
import re
import struct
import zlib
import zipfile

ROOT = Path(__file__).resolve().parents[1]
THEME = ROOT / "THEMES/helloredio"
source = (THEME / "theme.yml").read_text()
assert source.startswith("---\nsummary:\n  name: helloredio\n")
assert "\t" not in source
colors = dict(re.findall(r"^  ([A-Z0-9_]+):\s+0x([0-9A-F]{6})$", source, re.M))
assert set(colors) == {
    "PRIMARY1", "PRIMARY2", "PRIMARY3", "SECONDARY1", "SECONDARY2",
    "SECONDARY3", "FOCUS", "EDIT", "ACTIVE", "WARNING", "DISABLED", "QM_BG", "QM_FG",
}
assert len(source.split("colors:\n")[1].splitlines()) == 13


def luminance(value):
    channels = [int(value[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return sum(weight * (c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4)
               for weight, c in zip((.2126, .7152, .0722), channels))


for fg, bg in [("PRIMARY1", "SECONDARY2"), ("PRIMARY1", "SECONDARY3"),
               ("SECONDARY1", "PRIMARY2"), ("PRIMARY2", "FOCUS"),
               ("PRIMARY2", "EDIT"), ("PRIMARY1", "ACTIVE"),
               ("WARNING", "SECONDARY3"), ("QM_FG", "QM_BG")]:
    a, b = sorted((luminance(colors[fg]), luminance(colors[bg])))
    ratio = (b + .05) / (a + .05)
    assert ratio >= 4.5, (fg, bg, ratio)


def check_png(path, dimensions):
    data = path.read_bytes()
    assert data[:8] == b"\x89PNG\r\n\x1a\n"
    pos, compressed, kinds = 8, bytearray(), []
    while pos < len(data):
        size = struct.unpack_from(">I", data, pos)[0]
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + size]
        crc = struct.unpack_from(">I", data, pos + 8 + size)[0]
        assert zlib.crc32(kind + body) == crc
        kinds.append(kind)
        if kind == b"IHDR":
            w, h, depth, mode, _, _, interlaced = struct.unpack(">IIBBBBB", body)
            assert (w, h) == dimensions and depth == 8 and mode in (2, 6)
            assert interlaced == 0
        if kind == b"IDAT":
            compressed.extend(body)
        pos += size + 12
    assert kinds[0] == b"IHDR" and kinds[-1] == b"IEND" and pos == len(data)
    assert len(zlib.decompress(compressed)) == h * (1 + w * (4 if mode == 6 else 3))


for name in ("logo.png", "background_320x240.png"):
    check_png(THEME / name, (320, 240))
check_png(ROOT / "preview.png", (1000, 720))
with zipfile.ZipFile(ROOT / "helloredio.zip") as archive:
    assert archive.testzip() is None
    expected = {f"THEMES/helloredio/{name}" for name in (
        "theme.yml", "logo.png", "background_320x240.png", "readme.txt")}
    assert set(archive.namelist()) == expected
    for name in expected:
        assert archive.read(name) == (ROOT / name).read_bytes()
print("PASS: 13 color roles, 8 contrast pairs, PNGs, and install archive.")
