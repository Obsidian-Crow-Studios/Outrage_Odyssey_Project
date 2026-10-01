#!/usr/bin/env python3
"""Solid wall bays that meet the existing hatch module on a 64x32 diamond grid.

The window cell is not drawn here. The diner stamps godot/assets/props/hatch_se.png
itself (flip_h on the northwest wall). These PNGs are only the solid bays: one
32px cell, the grid step, with the hatch's outline, top thickness, cream face,
and green base. Neighbors of a window are separate cells whose edge is cut to
the hatch's real alpha so the seam is the hatch's own outline.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DINER = ROOT / "godot" / "assets" / "tiles" / "diner"
HATCH_PATH = ROOT / "godot" / "assets" / "props" / "hatch_se.png"

CELL = 32
CLEAR = (0, 0, 0, 0)
INK = (8, 8, 8, 255)

# Vertical build of one bay, under the 2:1 top line. Depths are counted off the
# hatch's own frame (top slab, cream face, green base), not a stretched copy.
CAP = 5
CREAM = 38
GREEN = 12
FACE = 1 + CAP + CREAM + GREEN + 1  # ink, cap, cream, green, ink


def top_of(x: int) -> int:
    """2:1. Column 31 lands on the next cell's column 0 after the +16 step."""
    return (x + 1) // 2


def canvas_h() -> int:
    return top_of(CELL - 1) + FACE + 2


def _sample_row(hatch: Image.Image, pred) -> list[tuple[int, int, int, int]]:
    """CELL distinct pixels of this material, spread across the hatch. Not one column."""
    px = hatch.load()
    w, h = hatch.size
    found: list[tuple[int, int, int, int]] = []
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if c[3] > 200 and pred(c):
                found.append(c)
    if len(found) < 4:
        return [(232, 216, 184, 255)] * CELL
    out = []
    for i in range(CELL):
        j = int(round(i * (len(found) - 1) / (CELL - 1)))
        out.append(found[j])
    return out


def _is_cream(c) -> bool:
    r, g, b, a = c
    # Warm face, not the window's white glass.
    return r > 180 and r < 245 and 150 < g < 230 and 100 < b < 200 and r > b + 20


def _is_green(c) -> bool:
    r, g, b, a = c
    return g > r + 20 and g > 50 and r < 90 and b < 100


def _is_cap(c) -> bool:
    r, g, b, a = c
    return r > 230 and 200 < g < 245 and 160 < b < 220 and r > b + 15


def build_wall(hatch: Image.Image) -> Image.Image:
    cream = _sample_row(hatch, _is_cream)
    green = _sample_row(hatch, _is_green)
    cap = _sample_row(hatch, _is_cap)
    h = canvas_h()
    img = Image.new("RGBA", (CELL, h), CLEAR)
    px = img.load()
    for x in range(CELL):
        y0 = top_of(x)
        # Outline, top thickness, cream face, green base, outline.
        px[x, y0] = INK
        for i in range(CAP):
            px[x, y0 + 1 + i] = cap[x]
        lip = y0 + 1 + CAP
        px[x, lip] = (200, 176, 144, 255)
        for i in range(CREAM - 1):
            px[x, lip + 1 + i] = cream[x]
        g0 = y0 + 1 + CAP + CREAM
        for i in range(GREEN):
            px[x, g0 + i] = green[x]
        px[x, g0 + GREEN] = INK
    return img


def origin_for(size: tuple[int, int], ox: int = 0, oy_extra: int = 0) -> tuple[int, int]:
    """Godot texture_origin. Texture top sits on the diamond top (cell.y - 16)."""
    w, h = size
    oy = (h - 32) // 2 + oy_extra
    return ox, oy


def stamp(canvas: dict, img: Image.Image, gx: int, gy: int, origin: tuple[int, int], mark: int) -> None:
    px = img.load()
    w, h = img.size
    cx = (gx - gy) * CELL
    cy = (gx + gy) * (CELL // 2)
    ox, oy = origin
    tlx = cx - w // 2 + ox
    tly = cy - h // 2 + oy
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if c[3] < 40:
                continue
            key = (tlx + x, tly + y)
            prev = canvas.get(key)
            if prev is None:
                canvas[key] = (c, mark)
            else:
                # Later stamp wins visually; keep both marks so overlap is visible.
                canvas[key] = (c, prev[1] | mark)


def marks_touch(canvas: dict, a: int, b: int) -> tuple[int, int]:
    """Return (overlap pixels, contact pixels) between two marks."""
    both = 0
    owned = {m: set() for m in (a, b)}
    for (x, y), (_c, m) in canvas.items():
        if m & a and m & b:
            both += 1
        elif m & a:
            owned[a].add((x, y))
        elif m & b:
            owned[b].add((x, y))
    contact = 0
    for x, y in owned[a]:
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n in owned[b]:
                contact += 1
                break
    return both, contact


MARK_WALL = 1
MARK_WIN = 2
MARK_WALL2 = 4


def _edge_ys(img: Image.Image, origin: tuple[int, int], gx: int) -> dict[int, tuple[int, int]]:
    """Opaque top and bottom in screen space, keyed by screen x."""
    px = img.load()
    w, h = img.size
    cx = gx * CELL
    cy = gx * (CELL // 2)
    tlx = cx - w // 2 + origin[0]
    tly = cy - h // 2 + origin[1]
    cols: dict[int, list[int]] = {}
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 40:
                cols.setdefault(tlx + x, []).append(tly + y)
    return {x: (min(ys), max(ys)) for x, ys in cols.items()}


def align_wall_origin(wall: Image.Image, hatch: Image.Image) -> tuple[int, int]:
    """Shift the solid bay so its top line sits on the hatch's top line.

    The same shift applies to every solid bay, so they still abut each other.
    """
    base = origin_for(wall.size)
    h_origin = origin_for(hatch.size)
    hatch_edge = _edge_ys(hatch, h_origin, 0)
    best = base
    best_score = 10**9
    for ox in range(-6, 7):
        for oy in range(-20, 21):
            origin = (base[0] + ox, base[1] + oy)
            wall_edge = _edge_ys(wall, origin, 0)
            err = 0
            n = 0
            for x, (ht, hb) in hatch_edge.items():
                if x not in wall_edge:
                    continue
                wt, wb = wall_edge[x]
                err += abs(wt - ht) + abs(wb - hb)
                n += 1
            if n < 8:
                continue
            score = err / n
            if score < best_score:
                best_score = score
                best = origin
    print("aligned wall origin", best, "mean edge error", round(best_score, 2))
    return best


def fit_neighbors(wall: Image.Image, hatch: Image.Image, w_origin: tuple[int, int]) -> tuple[Image.Image, Image.Image, tuple[int, int], tuple[int, int]]:
    """Cut the bays beside a window so their pixels meet the hatch and nothing covers it.

    West bay is the cell at gx-1 (its right edge meets the hatch).
    East bay is the cell at gx+1 (its left edge meets the hatch).
    """
    h_origin = origin_for(hatch.size)
    # Screen-space of three cells: wall west, hatch, wall east.
    canvas: dict = {}
    stamp(canvas, wall, 0, 0, w_origin, MARK_WALL)
    stamp(canvas, hatch, 1, 0, h_origin, MARK_WIN)
    stamp(canvas, wall, 2, 0, w_origin, MARK_WALL2)

    def build(which: int, gx: int) -> Image.Image:
        # Start from the wall stamp, drop any pixel the hatch also owns,
        # then grow the bay by one pixel where a hatch pixel is still not touching it.
        cells = {}
        for (x, y), (c, m) in canvas.items():
            if m & which and not (m & MARK_WIN):
                cells[(x, y)] = c
        hatch_px = {(x, y) for (x, y), (_c, m) in canvas.items() if m & MARK_WIN}
        # Grow until every hatch pixel that faces this bay touches the bay,
        # but never paint over the hatch and never leave this cell's x-range
        # plus a small margin already inside the wall canvas.
        cx = (gx - 0) * CELL
        # Ownership is the wall's own x span, expanded by the hatch overlap we deleted.
        xs = [x for (x, _y) in cells]
        if not xs:
            return wall.copy()
        x_lo, x_hi = min(xs) - 2, max(xs) + 2
        changed = True
        guard = 0
        while changed and guard < 8:
            changed = False
            guard += 1
            extra = []
            for hx, hy in hatch_px:
                neighbors = ((hx + 1, hy), (hx - 1, hy), (hx, hy + 1), (hx, hy - 1))
                if any(n in cells for n in neighbors):
                    continue
                # Only close a gap that sits inside this bay's x span.
                for nx, ny in neighbors:
                    if nx < x_lo or nx > x_hi or (nx, ny) in hatch_px or (nx, ny) in cells:
                        continue
                    # Use the nearest existing bay pixel's color so the extension
                    # is the cell, not a new fill laid over the seam.
                    best = None
                    best_d = 99
                    for dx in range(-3, 4):
                        for dy in range(-3, 4):
                            p = (nx + dx, ny + dy)
                            if p in cells:
                                d = abs(dx) + abs(dy)
                                if d < best_d:
                                    best_d = d
                                    best = cells[p]
                    if best is not None and best_d <= 3:
                        extra.append(((nx, ny), best))
            for p, c in extra:
                if p not in cells and p not in hatch_px:
                    cells[p] = c
                    changed = True
        if not cells:
            return wall.copy()
        xs = [p[0] for p in cells]
        ys = [p[1] for p in cells]
        minx, miny, maxx, maxy = min(xs), min(ys), max(xs), max(ys)
        out = Image.new("RGBA", (maxx - minx + 1, maxy - miny + 1), CLEAR)
        op = out.load()
        for (x, y), c in cells.items():
            op[x - minx, y - miny] = c
        # texture_origin so this image lands on the same screen pixels.
        # tl = cell - size/2 + origin  => origin = tl - cell + size/2
        # We stored absolute screen coords. cell center:
        cell = (gx * CELL, gx * (CELL // 2))
        # The image's (0,0) is screen (minx, miny), and that must equal
        # cell - size/2 + origin.
        ox = minx - cell[0] + out.size[0] // 2
        oy = miny - cell[1] + out.size[1] // 2
        out.info["origin"] = (ox, oy)
        return out

    west = build(MARK_WALL, 0)
    east = build(MARK_WALL2, 2)
    return west, east, west.info["origin"], east.info["origin"]


def flip_h(img: Image.Image) -> Image.Image:
    return img.transpose(Image.FLIP_LEFT_RIGHT)


def save(img: Image.Image, name: str) -> None:
    path = DINER / name
    img.save(path)
    print(f"wrote {path} {img.size}")


def preview(wall, west, east, hatch, w_origin, west_o, east_o, h_origin) -> None:
    # NE run gx 2..6, window at gx 4. Plus a solid-solid pair.
    canvas: dict = {}
    for gx in range(2, 8):
        if gx == 4:
            stamp(canvas, hatch, gx, -1, h_origin, MARK_WIN)
        elif gx == 3:
            stamp(canvas, west, gx, -1, west_o, MARK_WALL)
        elif gx == 5:
            stamp(canvas, east, gx, -1, east_o, MARK_WALL)
        else:
            stamp(canvas, wall, gx, -1, w_origin, MARK_WALL)
    if not canvas:
        return
    xs = [p[0] for p in canvas]
    ys = [p[1] for p in canvas]
    minx, miny = min(xs), min(ys)
    img = Image.new("RGBA", (max(xs) - minx + 1, max(ys) - miny + 1), (32, 36, 32, 255))
    px = img.load()
    for (x, y), (c, m) in canvas.items():
        if m & MARK_WIN and m & MARK_WALL:
            px[x - minx, y - miny] = (255, 0, 0, 255)
        else:
            px[x - minx, y - miny] = c
    big = img.resize((img.width * 3, img.height * 3), Image.NEAREST)
    out = Path("/tmp/wall_meet_preview.png")
    big.save(out)
    print("preview", out, img.size)


def main() -> None:
    hatch = Image.open(HATCH_PATH).convert("RGBA")
    wall = build_wall(hatch)
    w_origin = align_wall_origin(wall, hatch)
    west, east, west_o, east_o = fit_neighbors(wall, hatch, w_origin)
    h_origin = origin_for(hatch.size)

    # Prove solids abut, and the fitted bays meet the hatch without covering it.
    pair: dict = {}
    stamp(pair, wall, 0, 0, w_origin, MARK_WALL)
    stamp(pair, wall, 1, 0, w_origin, MARK_WALL2)
    print("solid-solid overlap, contact", marks_touch(pair, MARK_WALL, MARK_WALL2))

    meet: dict = {}
    stamp(meet, west, 0, 0, west_o, MARK_WALL)
    stamp(meet, hatch, 1, 0, h_origin, MARK_WIN)
    stamp(meet, east, 2, 0, east_o, MARK_WALL2)
    print("west-hatch overlap, contact", marks_touch(meet, MARK_WALL, MARK_WIN))
    print("east-hatch overlap, contact", marks_touch(meet, MARK_WALL2, MARK_WIN))
    print("west origin", west_o, "east origin", east_o)
    print("wall origin", w_origin, "hatch origin", h_origin, "wall", wall.size, "hatch", hatch.size)

    save(wall, "wall_se.png")
    save(flip_h(wall), "wall_sw.png")
    save(west, "wall_se_west.png")
    save(east, "wall_se_east.png")
    # Northwest neighbors are the same bays mirrored. flip_h in the TileSet
    # would also work; these files keep the SW sources explicit.
    save(flip_h(west), "wall_sw_west.png")
    save(flip_h(east), "wall_sw_east.png")
    preview(wall, west, east, hatch, w_origin, west_o, east_o, h_origin)


if __name__ == "__main__":
    main()
