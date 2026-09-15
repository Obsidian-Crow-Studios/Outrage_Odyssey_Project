#!/usr/bin/env python3
"""Build Pass 2 diner floors+walls at IsoHelper 64x32 and slice to PNG.

Sheet layout (ArtSource/tilesets/diner-iso-walls-floors.png):
  Row 1 floors, 5 cells of 64x32 with 8px gaps: orange, cream, spill, rug, sidewalk
  Row 2 walls, 6 cells of 64x80 with 8px gaps: sw, se, corner_in, corner_out, door_se, window_se
"""

from __future__ import annotations

import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TILE_W, TILE_H = 64, 32
WALL_H = 48  # rise above the diamond
WALL_CANVAS_H = TILE_H + WALL_H  # 80

# Limited diner palette (chunky, not HD)
CLEAR = (0, 0, 0, 0)
BLACK = (16, 12, 14, 255)
GREEN = (56, 118, 78, 255)
GREEN_DK = (36, 86, 56, 255)
GREEN_LT = (84, 148, 102, 255)
CREAM = (244, 228, 196, 255)
CREAM_DK = (222, 200, 162, 255)
ORANGE = (228, 132, 56, 255)
ORANGE_DK = (188, 88, 36, 255)
ORANGE_LT = (244, 176, 104, 255)
BEIGE = (210, 188, 150, 255)
SPILL = (196, 72, 28, 255)
SPILL_DK = (148, 48, 20, 255)
GREY = (132, 132, 140, 255)
GREY_DK = (88, 88, 96, 255)
GREY_LT = (168, 168, 176, 255)


def new_canvas(w: int, h: int) -> list[list[tuple[int, int, int, int]]]:
    return [[CLEAR] * w for _ in range(h)]


def in_diamond(x: float, y: float, w: int = TILE_W, h: int = TILE_H) -> bool:
    dx = abs((x + 0.5) - w / 2.0) / (w / 2.0)
    dy = abs((y + 0.5) - h / 2.0) / (h / 2.0)
    return dx + dy <= 1.0


def diamond_outline(x: int, y: int, w: int = TILE_W, h: int = TILE_H) -> bool:
    if not in_diamond(x, y, w, h):
        return False
    for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
        if not in_diamond(nx, ny, w, h):
            return True
    return False


def unproject(x: int, y: int) -> tuple[float, float]:
    """Map diamond pixel toward a square grid for checkers."""
    cx = x - (TILE_W / 2.0 - 0.5)
    cy = (y - (TILE_H / 2.0 - 0.5)) * 2.0
    return cx, cy


def paint_floor(kind: str) -> list[list[tuple[int, int, int, int]]]:
    img = new_canvas(TILE_W, TILE_H)
    for y in range(TILE_H):
        for x in range(TILE_W):
            if not in_diamond(x, y):
                continue
            if diamond_outline(x, y):
                img[y][x] = BLACK
                continue
            ux, uy = unproject(x, y)
            cell = (int(ux + 64) // 8 + int(uy + 64) // 8) & 1
            if kind == "orange":
                img[y][x] = ORANGE if cell else ORANGE_LT
            elif kind == "cream":
                img[y][x] = CREAM if cell else BEIGE
            elif kind == "spill":
                base = CREAM if cell else BEIGE
                dx = (x - 32) / 14.0
                dy = (y - 16) / 8.0
                blob = dx * dx + dy * dy
                if blob < 0.55:
                    img[y][x] = SPILL_DK if blob < 0.22 else SPILL
                elif blob < 0.75 and ((x + y) & 1):
                    img[y][x] = SPILL
                else:
                    img[y][x] = base
            elif kind == "rug":
                # green border, orange field
                dx = abs((x + 0.5) - TILE_W / 2.0) / (TILE_W / 2.0)
                dy = abs((y + 0.5) - TILE_H / 2.0) / (TILE_H / 2.0)
                ring = dx + dy
                if ring > 0.78:
                    img[y][x] = GREEN
                elif ring > 0.68:
                    img[y][x] = GREEN_DK
                else:
                    img[y][x] = ORANGE if ((x // 3 + y) & 1) else ORANGE_DK
            else:  # sidewalk
                quad_x = 0 if x < 32 else 1
                quad_y = 0 if y < 16 else 1
                img[y][x] = GREY if (quad_x + quad_y) & 1 else GREY_LT
                if x in (31, 32) or y in (15, 16):
                    img[y][x] = GREY_DK
    return img


def _edge_se(t: float) -> tuple[float, float]:
    # NE edge of footprint diamond: N(32,0) -> E(63,16)
    return 32 + t * 31, t * 16


def _edge_sw(t: float) -> tuple[float, float]:
    # NW edge: N(32,0) -> W(0,16)
    return 32 - t * 32, t * 16


def paint_wall(kind: str) -> list[list[tuple[int, int, int, int]]]:
    w, h = TILE_W, WALL_CANVAS_H
    img = new_canvas(w, h)
    # footprint lives in the bottom TILE_H rows
    base = WALL_H

    def put(x: int, y: int, c: tuple[int, int, int, int]) -> None:
        if 0 <= x < w and 0 <= y < h:
            img[y][x] = c

    def draw_face(axis: str, opening: str | None = None) -> None:
        # Chunky parallelogram: bottom along diamond edge, extruded inward + up.
        thick = 16  # soft-bounce: thicker joins for SE/SW abut
        inward = (-0.75, 0.40) if axis == "se" else (0.75, 0.40)
        for t_i in range(33):
            t = t_i / 32.0
            bx, by = _edge_se(t) if axis == "se" else _edge_sw(t)
            panel = int(t * 5)
            for k in range(thick):
                fx = bx + inward[0] * k
                fy = by + inward[1] * k
                for rise in range(WALL_H + 1):
                    u = t
                    v = rise / float(WALL_H)
                    skip = False
                    if opening == "door" and 0.22 < u < 0.78 and v < 0.82:
                        skip = True
                    if opening == "window" and 0.28 < u < 0.72 and 0.36 < v < 0.82:
                        skip = True
                    if skip:
                        continue
                    x = int(round(fx))
                    y = int(round(base + fy - rise))
                    # Soft-bounce: no vertical black end-caps (seam cause); top/bottom rails only
                    edge = rise <= 0 or rise >= WALL_H
                    if edge:
                        put(x, y, BLACK)
                        continue
                    if v < 0.42:
                        c = GREEN_DK if (panel & 1) else GREEN
                        if rise % 6 == 0:
                            c = GREEN_LT
                        put(x, y, c)
                    elif v < 0.48:
                        put(x, y, BLACK)
                    else:
                        put(x, y, CREAM_DK if ((panel + rise) & 1) else CREAM)
            # door/window frames
            if opening == "door":
                for rise in range(int(WALL_H * 0.78)):
                    for u_edge in (0.22, 0.78):
                        if axis == "se":
                            bx, by = _edge_se(u_edge)
                        else:
                            bx, by = _edge_sw(u_edge)
                        put(int(round(bx)), int(round(base + by - rise)), BLACK)
                # lintel
                for t_i2 in range(int(0.22 * 32), int(0.78 * 32) + 1):
                    tt = t_i2 / 32.0
                    if axis == "se":
                        bx, by = _edge_se(tt)
                    else:
                        bx, by = _edge_sw(tt)
                    put(int(round(bx)), int(round(base + by - WALL_H * 0.78)), BLACK)
            if opening == "window":
                for u_edge in (0.32, 0.50, 0.68):
                    for rise in range(int(WALL_H * 0.38), int(WALL_H * 0.78)):
                        if axis == "se":
                            bx, by = _edge_se(u_edge)
                        else:
                            bx, by = _edge_sw(u_edge)
                        put(int(round(bx)), int(round(base + by - rise)), GREEN_DK)
                for v_edge in (0.38, 0.58, 0.78):
                    for t_i2 in range(int(0.32 * 32), int(0.68 * 32) + 1):
                        tt = t_i2 / 32.0
                        if axis == "se":
                            bx, by = _edge_se(tt)
                        else:
                            bx, by = _edge_sw(tt)
                        put(int(round(bx)), int(round(base + by - WALL_H * v_edge)), GREEN_DK)

    if kind == "sw":
        draw_face("sw")
    elif kind == "se":
        draw_face("se")
    elif kind == "corner_in":
        draw_face("sw")
        draw_face("se")
    elif kind == "corner_out":
        # Outside corner toward camera: both faces, so the south tip reads as a room corner.
        draw_face("se")
        draw_face("sw")
    elif kind == "door_se":
        draw_face("se", opening="door")
    elif kind == "window_se":
        draw_face("se", opening="window")
    return img


def paint_wall_span(
    axis: str,
    n_cells: int,
    wall_h: int = WALL_H,
    door_cell: int | None = None,
) -> list[list[tuple[int, int, int, int]]]:
    """One iso face along n diamond edges — continuous cream top, no per-cell picket.

    SE along +gx: first-module diamond matches `wall_se` (N tip at x=32).
    SW along +gy: first-module diamond is on the right so the span grows left.
    """
    n_cells = max(1, n_cells)
    steps = n_cells * 32
    thick = 16
    inward = (-0.75, 0.40) if axis == "se" else (0.75, 0.40)
    if axis == "se":
        origin_x = 0
        w = 32 + n_cells * 32 + 24
    else:
        origin_x = n_cells * 32
        w = origin_x + 64 + 24
    h = wall_h + n_cells * 16 + TILE_H + 8
    img = new_canvas(w, h)
    base = wall_h

    def put(x: int, y: int, c: tuple[int, int, int, int]) -> None:
        if 0 <= x < w and 0 <= y < h:
            img[y][x] = c

    for t_i in range(steps + 1):
        s = t_i / 32.0
        cell = min(int(s), n_cells - 1)
        t_local = s - cell
        if axis == "se":
            bx = origin_x + 32 + s * 32
            by = s * 16
        else:
            bx = origin_x + 32 - s * 32
            by = s * 16
        panel = int(s * 5)
        for k in range(thick):
            fx = bx + inward[0] * k
            fy = by + inward[1] * k
            for rise in range(wall_h + 1):
                v = rise / float(max(wall_h, 1))
                skip = False
                if door_cell is not None and cell == door_cell and 0.22 < t_local < 0.78 and v < 0.82:
                    skip = True
                if skip:
                    continue
                x = int(round(fx))
                y = int(round(base + fy - rise))
                edge = rise <= 0 or rise >= wall_h
                if edge:
                    put(x, y, BLACK)
                    continue
                if v < 0.42:
                    c = GREEN_DK if (panel & 1) else GREEN
                    if rise % 6 == 0:
                        c = GREEN_LT
                    put(x, y, c)
                elif v < 0.48:
                    put(x, y, BLACK)
                else:
                    put(x, y, CREAM_DK if ((panel + rise) & 1) else CREAM)
        if door_cell is not None and cell == door_cell:
            for rise in range(int(wall_h * 0.78)):
                for u_edge in (0.22, 0.78):
                    ss = cell + u_edge
                    if axis == "se":
                        dx = origin_x + 32 + ss * 32
                        dy = ss * 16
                    else:
                        dx = origin_x + 32 - ss * 32
                        dy = ss * 16
                    put(int(round(dx)), int(round(base + dy - rise)), BLACK)
            for t_i2 in range(int(0.22 * 32), int(0.78 * 32) + 1):
                ss = cell + t_i2 / 32.0
                if axis == "se":
                    dx = origin_x + 32 + ss * 32
                    dy = ss * 16
                else:
                    dx = origin_x + 32 - ss * 32
                    dy = ss * 16
                put(int(round(dx)), int(round(base + dy - wall_h * 0.78)), BLACK)
    return img


def blit(
    dest: list[list[tuple[int, int, int, int]]],
    src: list[list[tuple[int, int, int, int]]],
    ox: int,
    oy: int,
) -> None:
    for y, row in enumerate(src):
        for x, c in enumerate(row):
            if c[3] == 0:
                continue
            dest[oy + y][ox + x] = c


def write_png(path: Path, rows: list[list[tuple[int, int, int, int]]]) -> None:
    h = len(rows)
    w = len(rows[0])
    raw = b"".join(b"\x00" + bytes(c for px in row for c in px) for row in rows)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    )


IMPORT_TEMPLATE = """[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://{uid}"
path="res://.godot/imported/{name}.png-{digest}.ctex"
metadata={{
"vram_texture": false
}}

[deps]

source_file="res://assets/tiles/{name}.png"
dest_files=["res://.godot/imported/{name}.png-{digest}.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def write_import(path: Path, uid: str) -> None:
    digest = f"{path.stem}64iso{len(path.stem):02d}"[:22]
    path.with_suffix(".png.import").write_text(
        IMPORT_TEMPLATE.format(uid=uid, name=path.stem, digest=digest),
        encoding="utf-8",
    )


def main() -> None:
    floors = {
        "floor_a": paint_floor("orange"),
        "floor_b": paint_floor("cream"),
        "floor_dirty": paint_floor("spill"),
        "floor_mat": paint_floor("rug"),
        "floor_sidewalk": paint_floor("sidewalk"),
    }
    walls = {
        "wall_sw": paint_wall("sw"),
        "wall_se": paint_wall("se"),
        "wall_corner_in": paint_wall("corner_in"),
        "wall_corner_out": paint_wall("corner_out"),
        "door_se": paint_wall("door_se"),
        "window_se": paint_wall("window_se"),
    }

    gap = 8
    sheet_w = 6 * TILE_W + 7 * gap
    sheet_h = gap + TILE_H + gap + WALL_CANVAS_H + gap
    sheet = new_canvas(sheet_w, sheet_h)
    for i, key in enumerate(["floor_a", "floor_b", "floor_dirty", "floor_mat", "floor_sidewalk"]):
        blit(sheet, floors[key], gap + i * (TILE_W + gap), gap)
    for i, key in enumerate(["wall_sw", "wall_se", "wall_corner_in", "wall_corner_out", "door_se", "window_se"]):
        blit(sheet, walls[key], gap + i * (TILE_W + gap), gap + TILE_H + gap)

    source = ROOT / "ArtSource" / "tilesets" / "diner-iso-walls-floors.png"
    write_png(source, sheet)

    out = ROOT / "godot" / "assets" / "tiles"
    uids = {
        "floor_a": "cflooraorange001",
        "floor_b": "cfloorbcream0001",
        "floor_dirty": "cfloordirty00001",
        "floor_mat": "cfloormatrug0001",
        "floor_sidewalk": "cfloorsidewalk01",
        "wall_sw": "cwallswaxis0001",
        "wall_se": "cwallseaxis0001",
        "wall_corner_in": "cwallcornerin01",
        "wall_corner_out": "cwallcornerout1",
        "door_se": "cdoorseaxis0001",
        "window_se": "cwindowseaxis01",
    }
    for name, img in {**floors, **walls}.items():
        p = out / f"{name}.png"
        write_png(p, img)
        write_import(p, uids[name])
    print(f"wrote source {source} ({sheet_w}x{sheet_h})")
    print(f"sliced {len(floors)+len(walls)} tiles into {out}")
    print(f"floor cells {TILE_W}x{TILE_H}; wall cells {TILE_W}x{WALL_CANVAS_H}")


if __name__ == "__main__":
    main()
