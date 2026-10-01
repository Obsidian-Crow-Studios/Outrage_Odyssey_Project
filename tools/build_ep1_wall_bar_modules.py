#!/usr/bin/env python3
"""Ep1 diner wall + straight-bar modules.

One-cell (32px) TileSet graphics for Diamond Down 64x32.
Neighbors abut: open run edges, no center shell, no overlap.

Wall language comes from the hatch prop: cream frame, green base,
and a visible top thickness. The hatch sprite is not stamped as a wall.
"""

from __future__ import annotations

import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "godot" / "assets" / "tiles" / "diner"

CELL_W = 32
CLEAR = (0, 0, 0, 0)
INK = (16, 12, 14, 255)
CREAM = (240, 232, 208, 255)
CREAM_TOP = (214, 196, 164, 255)
CREAM_HI = (250, 244, 226, 255)
CREAM_REVEAL = (186, 164, 132, 255)
GREEN = (40, 96, 56, 255)
GREEN_DK = (24, 72, 40, 255)
GREEN_PLINTH = (16, 52, 30, 255)
GLASS = (22, 40, 38, 255)
GLASS_HI = (46, 74, 68, 255)
DOOR = (42, 32, 28, 255)
DOOR_DK = (22, 16, 14, 255)
TOP = (248, 244, 236, 255)
TOP_LIP = (196, 180, 152, 255)
BAR_GREEN = (28, 84, 52, 255)
BAR_GREEN_DK = (16, 56, 34, 255)
CRACK = (232, 224, 208, 255)

# Wall face. Depth of the top cap matches the hatch frame's visible thickness.
CAP = 7
FACE = 36
WAIN = 15
PLINTH = 4
Y0 = 2


def new_canvas(w: int, h: int):
    return [[CLEAR for _ in range(w)] for _ in range(h)]


def put(img, x: int, y: int, c) -> None:
    if c[3] == 0:
        return
    h = len(img)
    w = len(img[0])
    if 0 <= x < w and 0 <= y < h:
        img[y][x] = c


def y_back(x: int) -> int:
    return Y0 + (x // 2)


def y_front(x: int) -> int:
    return y_back(x) + CAP


def y_face_bot(x: int) -> int:
    return y_front(x) + FACE


def y_plinth_bot(x: int) -> int:
    return y_face_bot(x) + PLINTH


def wall_canvas_h() -> int:
    return y_plinth_bot(CELL_W - 1) + 2


def paint_wall(opening: str | None = None) -> list:
    """Solid bay. Left and right columns stay open so the next cell continues."""
    h = wall_canvas_h()
    img = new_canvas(CELL_W, h)
    for x in range(CELL_W):
        yb = y_back(x)
        yf = y_front(x)
        ybot = y_face_bot(x)
        ypin = y_plinth_bot(x)
        # Top plane — the wall's thickness, darker than the front face.
        for y in range(yb, yf):
            put(img, x, y, CREAM_TOP)
        put(img, x, yb, INK)
        # Front lip of the cap.
        put(img, x, yf - 1, CREAM_HI)
        put(img, x, yf, INK)
        # Front face: cream over a green base.
        split = ybot - WAIN
        for y in range(yf + 1, ybot):
            put(img, x, y, CREAM if y < split else (GREEN if (y // 2) % 2 == 0 else GREEN_DK))
        put(img, x, split, INK)
        # Plinth steps down — green base thickness, like the hatch foot.
        for y in range(ybot, ypin):
            put(img, x, y, GREEN_PLINTH if y > ybot else GREEN_DK)
        put(img, x, ybot, INK)
        put(img, x, ypin - 1, INK)
    if opening == "window":
        _punch_window(img)
    elif opening == "door":
        _punch_door(img)
    return img


def _punch_window(img) -> None:
    """Framed opening. Outer columns stay identical to the solid bay."""
    x0, x1 = 7, 24
    for x in range(x0, x1 + 1):
        yf = y_front(x)
        split = y_face_bot(x) - WAIN
        # Opening lives in the cream, above the green base. Sill keeps thickness.
        top = yf + 6
        bot = split - 3
        if bot - top < 8:
            continue
        for y in range(top, bot):
            put(img, x, y, GLASS if (x + y) % 5 else GLASS_HI)
        # Cream frame band.
        frame = 3
        for y in range(top - frame, top):
            put(img, x, y, CREAM)
        for y in range(bot, bot + frame):
            put(img, x, y, CREAM)
        # Inner reveal: the frame's depth, offset like the hatch jamb.
        for y in range(top, bot):
            if x < x0 + frame or x > x1 - frame:
                put(img, x, y, CREAM)
        for y in range(top + 1, bot - 1):
            if x0 + frame <= x <= x0 + frame + 1 or x1 - frame - 1 <= x <= x1 - frame:
                put(img, x, y, CREAM_REVEAL)
        put(img, x, top - 1, INK)
        put(img, x, bot + frame - 1, INK)
    for x in range(x0, x1 + 1):
        yf = y_front(x)
        top = yf + 6
        bot = (y_face_bot(x) - WAIN) - 3
        frame = 3
        put(img, x, top, INK)
        put(img, x, bot - 1, INK)
    # Vertical jambs.
    for x in (x0, x1):
        yf = y_front(x)
        top = yf + 6 - 3
        bot = (y_face_bot(x) - WAIN) - 3 + 3
        for y in range(top, bot):
            put(img, x, y, INK)


def _punch_door(img) -> None:
    """Door in the bay. Outer columns and the top cap stay on the wall line."""
    x0, x1 = 8, 23
    for x in range(x0, x1 + 1):
        yf = y_front(x)
        ybot = y_face_bot(x)
        top = yf + 4
        # Leave the plinth as the threshold so the baseline still meets neighbors.
        bot = ybot - 1
        for y in range(top, bot):
            band = DOOR if ((y // 3) % 2 == 0) else DOOR_DK
            put(img, x, y, band)
        frame = 3
        for y in range(top, bot):
            if x < x0 + frame or x > x1 - frame:
                put(img, x, y, CREAM if x != x0 and x != x1 else INK)
        # Jamb depth.
        for y in range(top + 2, bot - 1):
            if x == x0 + frame or x == x1 - frame:
                put(img, x, y, CREAM_REVEAL)
        put(img, x, top, INK)
        put(img, x, top - 1, CREAM)
    for x in (x0, x1):
        yf = y_front(x)
        top = yf + 3
        bot = y_face_bot(x)
        for y in range(top, bot):
            put(img, x, y, INK)


def close_end(img, side: str) -> list:
    """Finish one end of a bay with the wall's own thickness. No side wing."""
    out = [row[:] for row in img]
    h = len(out)
    w = len(out[0])
    cols = range(w - 6, w) if side == "east" else range(0, 6)
    arris = w - 7 if side == "east" else 6
    outer = w - 1 if side == "east" else 0
    for x in cols:
        for y in range(h):
            c = out[y][x]
            if c[3] == 0:
                continue
            if c == INK:
                continue
            # Side plane is darker so the end reads as thickness, not a second face.
            if c in (CREAM, CREAM_HI, CREAM_TOP):
                out[y][x] = CREAM_REVEAL
            elif c in (GREEN, GREEN_DK, GREEN_PLINTH):
                out[y][x] = GREEN_PLINTH
        # Keep the top and bottom outlines.
    for y in range(h):
        if out[y][arris][3]:
            out[y][arris] = INK
        if out[y][outer][3]:
            out[y][outer] = INK
    return out


def flip_h(img) -> list:
    return [list(reversed(row)) for row in img]


def paint_counter(kind: str) -> list:
    """One cell of the straight bar. Middle repeats; ends only close that end."""
    h = 4 + (CELL_W // 2) + 8 + 16 + 2
    img = new_canvas(CELL_W, h)
    top_d = 8
    face = 14
    for x in range(CELL_W):
        yb = 2 + (x // 2)
        yf = yb + top_d
        ybot = yf + face
        for y in range(yb, yf):
            put(img, x, y, TOP if y < yf - 2 else TOP_LIP)
        put(img, x, yb, INK)
        put(img, x, yf - 1, INK)
        for y in range(yf, ybot):
            put(img, x, y, BAR_GREEN if y < ybot - 4 else BAR_GREEN_DK)
        put(img, x, ybot - 1, INK)
        if kind == "broken" and 10 <= x <= 22 and yf - 3 <= (2 + x // 2) + 4:
            put(img, x, yf + 3, CRACK)
            put(img, x, yf + 4, INK)
            if x % 2 == 0:
                put(img, x, yf + 6, INK)
    if kind == "west":
        img = _close_counter(img, "west")
    elif kind == "east":
        img = _close_counter(img, "east")
    elif kind == "broken":
        # Crack stays inside the repeating silhouette so neighbors still abut.
        pass
    return img


def _close_counter(img, side: str) -> list:
    out = [row[:] for row in img]
    h = len(out)
    w = len(out[0])
    cols = range(0, 5) if side == "west" else range(w - 5, w)
    arris = 5 if side == "west" else w - 6
    outer = 0 if side == "west" else w - 1
    for x in cols:
        for y in range(h):
            c = out[y][x]
            if c[3] == 0 or c == INK:
                continue
            if c in (TOP, TOP_LIP):
                out[y][x] = TOP_LIP
            else:
                out[y][x] = BAR_GREEN_DK
    for y in range(h):
        if out[y][arris][3]:
            out[y][arris] = INK
        if out[y][outer][3]:
            out[y][outer] = INK
    return out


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


def build() -> dict[str, list]:
    wall = paint_wall()
    window = paint_wall("window")
    door = paint_wall("door")
    # SW is the true horizontal mirror so the east/west run slopes the other way.
    modules = {
        "wall_se": wall,
        "wall_sw": flip_h(wall),
        "window_se": window,
        "door_se": door,
        "wall_corner_east": close_end(wall, "east"),
        "wall_corner_west": close_end(wall, "west"),
        # South tips use the same closed ends; the south run is wall_se.
        "wall_corner_south": close_end(wall, "east"),
        "wall_corner_north": close_end(wall, "west"),
        "counter_run": paint_counter("mid"),
        "counter_run_w": paint_counter("west"),
        "counter_run_e": paint_counter("east"),
        "counter_run_broken": paint_counter("broken"),
    }
    # East/west wall ends: the perpendicular run's end cap is the flipped close.
    # North tip (-1,-1) closes the west end of the north wall.
    # East tip (FLOOR_W,-1) closes the east end of the north wall.
    # West tip (-1, FLOOR_H) closes the west end of the south wall (same art).
    # South tip closes the east end of the south wall.
    # The SW run itself uses wall_sw; its tips are the flipped closes so the
    # east wall's north end and the west wall's south end meet the corners.
    modules["wall_corner_ne_sw"] = flip_h(close_end(wall, "west"))
    return modules


def main() -> None:
    modules = build()
    # Corner files used by the tileset. NE/SE are east-closed wall_se.
    # NW/SW are west-closed wall_se. The SW-axis tips are separate files
    # consumed as the first/last east and west wall cells via placement,
    # not as a second layer.
    write_names = [
        "wall_se",
        "wall_sw",
        "window_se",
        "door_se",
        "wall_corner_east",
        "wall_corner_west",
        "wall_corner_south",
        "wall_corner_north",
        "counter_run",
        "counter_run_w",
        "counter_run_e",
        "counter_run_broken",
    ]
    for name in write_names:
        path = OUT / f"{name}.png"
        write_png(path, modules[name])
        print(f"{name} {len(modules[name][0])}x{len(modules[name])}")
    # SW end caps live next to the straight SW modules.
    write_png(OUT / "wall_sw_end_n.png", modules["wall_corner_ne_sw"])
    write_png(OUT / "wall_sw_end_s.png", flip_h(close_end(paint_wall(), "east")))
    print("wall_sw_end_n", "wall_sw_end_s")


if __name__ == "__main__":
    main()
