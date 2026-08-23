#!/usr/bin/env python3
"""Slice Art Director-approved broken diner furniture into PNG props."""

from __future__ import annotations

import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import slice_jada_iso as S  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
GEN = Path("/opt/cursor/artifacts/assets/diner-iso-furniture-broken.png")
SRC = ROOT / "ArtSource" / "tilesets" / "diner-iso-furniture-broken.png"
OUT = ROOT / "godot" / "assets" / "props"

# Left→right per row (detected x-runs on 1536×1024 sheet).
ROW_NAMES = [
    [
        "booth_double_broken",
        "booth_single_broken",
        "table_toppled",
        "table_cracked",
        "chair_fallen",
        "stool_snapped",
    ],
    [
        "counter_l_broken",
        "counter_broken",
        "register_broken",
        "hatch_broken",
        "block_broken",
    ],
    ["glass_shatter", "plate_spill", "cup_spill", "menu_flat", "plant_dumped"],
]
SCALE = 4


def _bg_runs_x(rows, bpp, w, y0, y1, thresh=4):
    occ = [0] * w
    for y in range(y0, y1):
        r = rows[y]
        for x in range(w):
            c = S.pix(rows, bpp, x, y)
            if not S.is_bg(c):
                occ[x] += 1
    out = []
    i = 0
    while i < w:
        if occ[i] >= thresh:
            j = i
            while j < w and occ[j] >= thresh:
                j += 1
            if j - i > 8:
                out.append((i, j))
            i = j
        else:
            i += 1
    return out


def _y_bands(rows, bpp, w, h):
    yocc = []
    for y in range(h):
        n = 0
        for x in range(w):
            if not S.is_bg(S.pix(rows, bpp, x, y)):
                n += 1
        yocc.append(n)
    bands = []
    i = 0
    while i < h:
        if yocc[i] >= 8:
            j = i
            while j < h and yocc[j] >= 8:
                j += 1
            if j - i > 20:
                bands.append((i, j))
            i = j
        else:
            i += 1
    return bands


def _to_sprite(cell):
    x0, y0, x1, y1 = S.content_bbox(cell)
    pad = 3
    x0 = max(0, x0 - pad)
    y0 = max(0, y0 - pad)
    x1 = min(len(cell[0]), x1 + pad)
    y1 = min(len(cell), y1 + pad)
    crop = [row[x0:x1] for row in cell[y0:y1]]
    return S.downscale(crop, SCALE)


def _write_import(path: Path) -> None:
    name = path.stem
    digest = f"prop{name}iso"[0:22]
    uid = "p" + "".join(ch for ch in name if ch.isalnum())[:14].ljust(14, "0")
    text = S.IMPORT.replace("res://assets/jada/", "res://assets/props/")
    path.with_suffix(".png.import").write_text(
        text.format(uid=uid, name=name, digest=digest), encoding="utf-8"
    )


def main() -> None:
    src = GEN if GEN.exists() else SRC
    if not src.exists():
        raise SystemExit("missing diner-iso-furniture-broken.png")
    SRC.parent.mkdir(parents=True, exist_ok=True)
    if src.resolve() != SRC.resolve():
        shutil.copy2(src, SRC)
    OUT.mkdir(parents=True, exist_ok=True)

    w, h, bpp, rows = S.read_png(src)
    bands = _y_bands(rows, bpp, w, h)
    print(f"source {src} {w}x{h} bands={len(bands)}")
    for names, (y0, y1) in zip(ROW_NAMES, bands):
        xs = _bg_runs_x(rows, bpp, w, y0, y1)
        print(f"  row {names[0]}.. xruns={len(xs)} expected={len(names)}")
        for i, name in enumerate(names):
            if i >= len(xs):
                print("  missing", name)
                continue
            x0, x1 = xs[i]
            cell = S.extract_cell(rows, bpp, x0, y0, x1, min(y1, h))
            img = _to_sprite(cell)
            path = OUT / f"{name}.png"
            S.write_png(path, img)
            _write_import(path)
            print(f"  {name}.png {len(img[0])}x{len(img)}")
    print("done")


if __name__ == "__main__":
    main()
