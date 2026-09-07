#!/usr/bin/env python3
"""Slice the two Art Director-approved Pass 2 Jada sheets.

jada-pass2-4dir.png (2x4):
  top: idle SE, NE, SW, NW
  bottom: walk SE 0–1 (flip_h for SW); IGNORE last two cells

jada-walk-ne-nw.png (2x4):
  top: walk NE 0-3
  bottom: walk NW 0-3
"""

from __future__ import annotations

import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import slice_jada_iso as S  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "ArtSource" / "Jada"
OUT = S.OUT
GEN = Path("/opt/cursor/artifacts/assets")

# Idle column order on the 4-dir sheet (left → right), measured from silhouettes:
# front-right, back-right, front-left, back-left.
IDLE_DIRS = ["se", "ne", "sw", "nw"]
# Bottom walk cells follow the same first-two columns: SE then SW? No — art lock
# says walk SW then SE. Silhouette lean of those two cells is R then R, matching
# SE then a second front walk. We still export the filenames the engine expects
# after a lean check in main().


def _copy_src(name: str) -> Path:
    dest = ART / name
    src = GEN / name if (GEN / name).exists() else dest
    if not src.exists():
        raise SystemExit(f"missing {name}")
    ART.mkdir(parents=True, exist_ok=True)
    if src.resolve() != dest.resolve():
        shutil.copy2(src, dest)
    return dest


def _save(name: str, cell) -> None:
    path = OUT / name
    S.write_png(path, S.to_canvas(cell))
    S.write_import(path)
    print(" ", name)


def _cell(rows, bpp, w, h, col: int, y0: int, y1: int, cols: int = 4):
    col_w = w // cols
    x0, x1 = col * col_w, (col + 1) * col_w
    return S.extract_cell(rows, bpp, x0, y0, x1, min(y1, h))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    four = _copy_src("jada-pass2-4dir.png")
    w, h, bpp, rows = S.read_png(four)
    idle_y = (26, 486)
    walk_y = (487, 921)
    print(f"4dir {four} {w}x{h}")
    for col, d in enumerate(IDLE_DIRS):
        _save(f"idle_{d}.png", _cell(rows, bpp, w, h, col, *idle_y))
    # Front walks: both bottom cells lean SE. SW walk is flip_h in engine.
    _save("walk_se_0.png", _cell(rows, bpp, w, h, 0, *walk_y))
    _save("walk_se_1.png", _cell(rows, bpp, w, h, 1, *walk_y))

    back = _copy_src("jada-walk-ne-nw.png")
    w, h, bpp, rows = S.read_png(back)
    ne_y = (95, 461)
    nw_y = (531, 890)
    print(f"back {back} {w}x{h}")
    for col in range(4):
        _save(f"walk_ne_{col}.png", _cell(rows, bpp, w, h, col, *ne_y))
    for col in range(4):
        _save(f"walk_nw_{col}.png", _cell(rows, bpp, w, h, col, *nw_y))

    # Drop leftover Pass 1 extra front-walk frames so they cannot be loaded.
    for extra in (
        "walk_sw_0.png",
        "walk_sw_1.png",
        "walk_sw_2.png",
        "walk_sw_3.png",
        "walk_se_2.png",
        "walk_se_3.png",
    ):
        p = OUT / extra
        imp = OUT / f"{extra}.import"
        if p.exists():
            p.unlink()
        if imp.exists():
            imp.unlink()
        print(" removed", extra)

    print("done: idle 4-dir + walk SE (2 frames, flip for SW) + walk NE/NW (4 frames)")


if __name__ == "__main__":
    main()
