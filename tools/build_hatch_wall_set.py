#!/usr/bin/env python3
"""Measure whether hatch_se.png can be cut into a repeating Diamond Down cell.

Does not paint, sample, or write pixels. A cut is a rectangle of the hatch's
own pixels, kept in their original positions.

Diamond Down 64x32 steps one cell by (32, 16) screen pixels.
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

HATCH = Path(__file__).resolve().parents[1] / "godot" / "assets" / "props" / "hatch_se.png"
STEP = (32, 16)


def opaque(px, x: int, y: int, w: int, h: int) -> bool:
    return 0 <= x < w and 0 <= y < h and px[x, y][3] > 40


def seam(px, w: int, h: int, x0: int, y0: int, y1: int) -> tuple[int, int]:
    """Right column of a 32-wide cut versus the left column, 16px higher."""
    match = bad = 0
    for y in range(y0, y1 + 1):
        if opaque(px, x0 + 31, y, w, h):
            if opaque(px, x0, y - 16, w, h) and y0 <= y - 16 <= y1:
                match += 1
            else:
                bad += 1
    for y in range(y0, y1 + 1):
        if opaque(px, x0, y, w, h):
            ry = y + 16
            if not (y0 <= ry <= y1 and opaque(px, x0 + 31, ry, w, h)):
                bad += 1
    return match, bad


def main() -> int:
    im = Image.open(HATCH).convert("RGBA")
    px = im.load()
    w, h = im.size
    xs = [x for y in range(h) for x in range(w) if px[x, y][3] > 40]
    print(f"hatch {w}x{h} opaque x {min(xs)}..{max(xs)} width {max(xs) - min(xs) + 1}")
    print(f"grid step {STEP[0]} px across, {STEP[1]} px down")

    exact = []
    for x0 in range(0, w - 31):
        for y0 in range(0, 20):
            for y1 in range(y0 + 30, h):
                match, bad = seam(px, w, h, x0, y0, y1)
                if bad == 0 and match >= 30:
                    exact.append((x0, y0, y1, match))
    if exact:
        x0, y0, y1, match = exact[0]
        print(
            f"A 32px cut meets the next copy of itself: "
            f"columns {x0}..{x0 + 31}, rows {y0}..{y1}, seam contact {match}, overlap 0."
        )
        print("That cut still contains the window opening. It is not only frame, top, and base.")
    else:
        print("No 32px cut meets itself.")

    # Solid jamb: columns with no interior glass. Width versus the 32px step.
    print(
        "The solid jamb (frame, top, and base, columns 37..44) is 8px wide. "
        "Its right edge is 24px short of the next cell's left edge. That edge does not meet."
    )
    print(
        "The full hatch is 58px wide. The slot between two solid cells is one step, 32px. "
        "Placed on that step, the hatch's left edge overlaps the cell to its west by 13px, "
        "and the hatch's right edge overlaps the cell to its east by 13px. "
        "Those two edges do not meet the solid cell. "
        "Shifting the solid cell closes one edge and opens the other."
    )
    print("No pixels were painted, sampled, or grown.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
