#!/usr/bin/env python3
"""Wall and bar TileSet cells cut from the hatch jamb and the counter face.

Each bay is 32px wide, the Diamond Down step. Column 31 of one cell is the
same pixels as column 0 of the next cell shifted by 16px, so neighbors abut.
The window keeps that outer shell and opens the hatch's framed glass in the
cream. It is not the hatch sprite stamped as a solid wall.
"""

from __future__ import annotations

import struct
import zlib
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DINER = ROOT / "godot" / "assets" / "tiles" / "diner"
HATCH = ROOT / "godot" / "assets" / "props" / "hatch_se.png"
COUNTER = ROOT / "godot" / "assets" / "props" / "counter_se.png"

CELL = 32
CLEAR = (0, 0, 0, 0)


def column(path: Path, x: int) -> list[tuple[int, int, int, int]]:
    im = Image.open(path).convert("RGBA")
    px = im.load()
    return [px[x, y] for y in range(im.height) if px[x, y][3] > 40]


def y_back(x: int) -> int:
    """2:1. x=31 lands on the next cell's x=0 after the +16 step."""
    return 1 + (x + 1) // 2


def new_canvas(h: int) -> list[list[tuple[int, int, int, int]]]:
    return [[CLEAR for _ in range(CELL)] for _ in range(h)]


def blit_template(template: list[tuple[int, int, int, int]]) -> list[list[tuple[int, int, int, int]]]:
    h = y_back(CELL - 1) + len(template) + 2
    img = new_canvas(h)
    for x in range(CELL):
        y0 = y_back(x)
        for i, c in enumerate(template):
            img[y0 + i][x] = c
    return img


def punch_window(img: list[list[tuple[int, int, int, int]]], template: list[tuple[int, int, int, int]], reveal, glass) -> None:
    """Opening stays off the edge columns so the shell still meets a solid bay."""
    ink = template[0]
    # Cream run of the jamb, between the top outline and the green base.
    greens = [i for i, c in enumerate(template) if c[1] > c[0] + 12 and c[1] > 40]
    if not greens:
        return
    g0 = greens[0]
    # Opening sits in the cream face, under the hatch top slab, above the sill.
    top = 12
    bot = g0 - 4
    x0, x1 = 6, 25
    if bot - top < 10:
        return
    for x in range(x0, x1 + 1):
        yb = y_back(x)
        for y in range(yb + top, yb + bot):
            img[y][x] = glass
        # Cream frame stays; ink the opening, then a 2px tan reveal inside it.
        img[yb + top][x] = ink
        img[yb + bot - 1][x] = ink
    for y_off in range(top, bot):
        for x in (x0, x1):
            img[y_back(x) + y_off][x] = ink
    for x in range(x0 + 1, x1):
        yb = y_back(x)
        for t in range(1, 3):
            img[yb + top + t][x] = reveal
            img[yb + bot - 1 - t][x] = reveal
    for y_off in range(top + 1, bot - 1):
        img[y_back(x0 + 1) + y_off][x0 + 1] = reveal
        img[y_back(x0 + 2) + y_off][x0 + 2] = reveal
        img[y_back(x1 - 1) + y_off][x1 - 1] = reveal
        img[y_back(x1 - 2) + y_off][x1 - 2] = reveal


def flip_h(img):
    return [list(reversed(row)) for row in img]


def write_png(path: Path, rows) -> None:
    h = len(rows)
    w = len(rows[0])
    raw = bytearray()
    for row in rows:
        raw.append(0)
        for px in row:
            raw.extend(px)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def reveal_color() -> tuple[int, int, int, int]:
    im = Image.open(HATCH).convert("RGBA")
    px = im.load()
    best = (160, 136, 104, 255)
    found = 0
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 200 and 140 <= r <= 180 and 110 <= g <= 155 and 80 <= b <= 120 and r > g > b:
                best = (r, g, b, 255)
                found += 1
    if found == 0:
        raise SystemExit("hatch reveal color missing")
    return best


def glass_color() -> tuple[int, int, int, int]:
    im = Image.open(HATCH).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 200 and r > 245 and g > 245 and b > 245:
                return (r, g, b, 255)
    return (248, 248, 248, 255)


def top_slab(n: int) -> list[tuple[int, int, int, int]]:
    """Cream pixels from the hatch's top surface, in the order they appear."""
    col = column(HATCH, 12)
    cream = []
    for c in col:
        r, g, b, a = c
        if a > 200 and r > 180 and g > 150 and b > 100 and not (g > r + 12):
            cream.append(c)
        if len(cream) >= n:
            break
    if len(cream) < n:
        raise SystemExit("hatch top slab shorter than the wall thickness")
    return cream[:n]


def build() -> dict[str, list]:
    # Hatch solid jamb, column 43: outline, cream face, green base, outline.
    wall_col = column(HATCH, 43)
    face = wall_col[1:]  # drop the jamb's own back outline; the bay draws one
    # Eight pixels of the hatch's top surface sit above that face. Same shell
    # on the solid bay and the window, so the edges still meet.
    ink = wall_col[0]
    arris = next(c for c in wall_col if c[0] > 240 and c[1] > 230)
    template = [ink, *top_slab(8), arris, *face]
    # Counter front, column 31: white top, green base.
    bar_col = column(COUNTER, 31)
    solid = blit_template(template)
    window = [row[:] for row in solid]
    punch_window(window, template, reveal_color(), glass_color())
    # Edge columns of the window must remain the solid shell.
    for y, row in enumerate(window):
        row[0] = solid[y][0]
        row[1] = solid[y][1]
        row[CELL - 2] = solid[y][CELL - 2]
        row[CELL - 1] = solid[y][CELL - 1]
    bar = blit_template(bar_col)
    modules = {
        "wall_se": solid,
        "wall_sw": flip_h(solid),
        "window_se": window,
        "window_sw": flip_h(window),
        "door_se": [row[:] for row in solid],
        "wall_corner_east": [row[:] for row in solid],
        "wall_corner_west": [row[:] for row in solid],
        "wall_corner_south": [row[:] for row in solid],
        "wall_corner_north": [row[:] for row in solid],
        "counter_run": bar,
    }
    return modules


def main() -> None:
    modules = build()
    for name, img in modules.items():
        path = DINER / f"{name}.png"
        write_png(path, img)
        print(f"{name} {len(img[0])}x{len(img)}")


if __name__ == "__main__":
    main()
