#!/usr/bin/env python3
"""Build multi-cell iso wall SPAN tiles for the TileMap ship path.

Per-cell 64×80 `wall_se` / `wall_sw` cream fills a screen-axis slab; iso pitch
(32,16) then reads as picket. One parallelogram along the whole diamond edge
keeps a continuous cream top. Same painter as `paint_wall()` — not Imagine.

Aseprite recut target: replace these PNGs at the listed pixel sizes.
"""

from __future__ import annotations

from pathlib import Path

from build_diner_iso_tiles import WALL_H, paint_wall_span, write_png

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "godot" / "assets" / "tiles" / "diner"

# Matches diner_level.gd enclosure ring: x0=-1,x1=12,y0=-1,y1=10
NORTH_CELLS = 14  # gx -1 .. 12
SIDE_CELLS = 12  # gy -1 .. 10
KITCHEN_CELLS = 2  # gx=8, gy=0..1
SOUTH_H = 20  # dollhouse cutaway (LAYOUT_LOCK south sill)
DOOR_CELL = 7  # gx=6 → index from gx=-1


def main() -> None:
    jobs = {
        "wall_span_north": (paint_wall_span("se", NORTH_CELLS, WALL_H), "cwallspannorth01"),
        "wall_span_south": (paint_wall_span("se", NORTH_CELLS, SOUTH_H, DOOR_CELL), "cwallspansouth01"),
        "wall_span_west": (paint_wall_span("sw", SIDE_CELLS, WALL_H), "cwallspanwest001"),
        "wall_span_east": (paint_wall_span("sw", SIDE_CELLS, WALL_H), "cwallspaneast001"),
        "wall_span_kitchen": (paint_wall_span("sw", KITCHEN_CELLS, WALL_H), "cwallspankitchen"),
    }
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (img, _uid) in jobs.items():
        p = OUT / f"{name}.png"
        write_png(p, img)
        print(f"{name}: {len(img[0])}x{len(img)} -> {p}")


if __name__ == "__main__":
    main()
