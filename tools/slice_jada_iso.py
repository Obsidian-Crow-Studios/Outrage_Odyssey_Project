#!/usr/bin/env python3
"""Slice Art Director-approved Jada iso sheet into idle/walk PNGs.

Source layout (jada-iso-pass1.png), 4 columns x 5 rows:
  cols L→R: SE, SW, NW, NE
  row 0: idle
  rows 1–4: walk frames 0–3
"""

from __future__ import annotations

import shutil
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC_GEN = Path("/opt/cursor/artifacts/assets/jada-iso-pass1.png")
SRC_REPO = ROOT / "ArtSource" / "Jada" / "jada-iso-pass1.png"
OUT = ROOT / "godot" / "assets" / "jada"

DIRS = ["se", "sw", "nw", "ne"]
SCALE = 4  # nearest-neighbor crunch toward chunky pixels
CANVAS_W = 48
CANVAS_H = 64


def read_png(path: Path):
    data = path.read_bytes()
    pos = 8
    idat = b""
    while pos < len(data):
        ln = struct.unpack(">I", data[pos : pos + 4])[0]
        tag = data[pos + 4 : pos + 8]
        body = data[pos + 8 : pos + 8 + ln]
        pos += 12 + ln
        if tag == b"IHDR":
            w, h, _bd, ct = struct.unpack(">IIBB", body[:10])
        elif tag == b"IDAT":
            idat += body
    raw = zlib.decompress(idat)
    bpp = 3 if ct == 2 else 4
    rows = []
    i = 0
    prev = bytearray(w * bpp)
    for _y in range(h):
        f = raw[i]
        i += 1
        row = bytearray(raw[i : i + w * bpp])
        i += w * bpp
        if f == 1:
            for x in range(w * bpp):
                row[x] = (row[x] + (row[x - bpp] if x >= bpp else 0)) & 255
        elif f == 2:
            for x in range(w * bpp):
                row[x] = (row[x] + prev[x]) & 255
        elif f == 3:
            for x in range(w * bpp):
                left = row[x - bpp] if x >= bpp else 0
                row[x] = (row[x] + ((left + prev[x]) // 2)) & 255
        elif f == 4:
            for x in range(w * bpp):
                a = row[x - bpp] if x >= bpp else 0
                b = prev[x]
                c = prev[x - bpp] if x >= bpp else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                row[x] = (row[x] + pr) & 255
        elif f != 0:
            raise SystemExit(f"unsupported png filter {f}")
        rows.append(row)
        prev = row
    return w, h, bpp, rows


def pix(rows, bpp, x, y):
    r = rows[y]
    i = x * bpp
    rgb = (r[i], r[i + 1], r[i + 2])
    a = r[i + 3] if bpp == 4 else 255
    return rgb + (a,)


def is_bg(c) -> bool:
    r, g, b = c[0], c[1], c[2]
    mx, mn = max(r, g, b), min(r, g, b)
    # Checker / paper only — do not eat cream clothing.
    return mn >= 230 and (mx - mn) <= 20


def write_png(path: Path, img: list[list[tuple[int, int, int, int]]]) -> None:
    h = len(img)
    w = len(img[0])
    raw = b"".join(b"\x00" + bytes(c for p in row for c in p) for row in img)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    )


IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://{uid}"
path="res://.godot/imported/{name}.png-{digest}.ctex"
metadata={{
"vram_texture": false
}}

[deps]

source_file="res://assets/jada/{name}.png"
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


def write_import(path: Path) -> None:
    name = path.stem
    digest = f"jada{name}iso"[0:22]
    uid = "c" + "".join(ch for ch in name if ch.isalnum())[:14].ljust(14, "0")
    path.with_suffix(".png.import").write_text(
        IMPORT.format(uid=uid, name=name, digest=digest), encoding="utf-8"
    )


def extract_cell(rows, bpp, x0, y0, x1, y1):
    cell = []
    for y in range(y0, y1):
        row = []
        for x in range(x0, x1):
            c = pix(rows, bpp, x, y)
            if is_bg(c):
                row.append((0, 0, 0, 0))
            else:
                # 5-bit crush — keep the sheet, don't restyle
                row.append((c[0] & 0xF8, c[1] & 0xF8, c[2] & 0xF8, 255))
        cell.append(row)
    return cell


def content_bbox(cell):
    h, w = len(cell), len(cell[0])
    xs, ys = [], []
    for y in range(h):
        for x in range(w):
            if cell[y][x][3] > 0:
                xs.append(x)
                ys.append(y)
    if not xs:
        return 0, 0, w, h
    return min(xs), min(ys), max(xs) + 1, max(ys) + 1


def downscale(cell, factor: int):
    h, w = len(cell), len(cell[0])
    nh, nw = max(1, h // factor), max(1, w // factor)
    out = []
    for y in range(nh):
        row = []
        for x in range(nw):
            row.append(cell[y * factor][x * factor])
        out.append(row)
    return out


def to_canvas(cell):
    x0, y0, x1, y1 = content_bbox(cell)
    pad = 4
    x0 = max(0, x0 - pad)
    y0 = max(0, y0 - pad)
    x1 = min(len(cell[0]), x1 + pad)
    y1 = min(len(cell), y1 + pad)
    crop = [row[x0:x1] for row in cell[y0:y1]]
    ch, cw = len(crop), len(crop[0])
    factor = max(SCALE, (cw + CANVAS_W - 1) // CANVAS_W, (ch + CANVAS_H - 1) // CANVAS_H)
    small = downscale(crop, factor)
    sx0, sy0, sx1, sy1 = content_bbox(small)
    small = [row[sx0:sx1] for row in small[sy0:sy1]]
    sh, sw = len(small), len(small[0])
    canvas = [[(0, 0, 0, 0)] * CANVAS_W for _ in range(CANVAS_H)]
    ox = max(0, (CANVAS_W - sw) // 2)
    oy = max(0, CANVAS_H - sh - 2)  # feet near bottom
    for y in range(min(sh, CANVAS_H - oy)):
        for x in range(min(sw, CANVAS_W - ox)):
            canvas[oy + y][ox + x] = small[y][x]
    return canvas


def main() -> None:
    src = SRC_GEN if SRC_GEN.exists() else SRC_REPO
    if not src.exists():
        raise SystemExit(f"missing sheet: {src}")
    SRC_REPO.parent.mkdir(parents=True, exist_ok=True)
    if src.resolve() != SRC_REPO.resolve():
        shutil.copy2(src, SRC_REPO)

    w, h, bpp, rows = read_png(src)
    # 4 equal columns. 5 content rows measured from the generated sheet.
    col_w = w // 4
    y_bands = [(17, 194), (214, 392), (410, 582), (604, 773), (794, 972)]
    names = []
    for row_i, (y0, y1) in enumerate(y_bands):
        for col_i, d in enumerate(DIRS):
            x0, x1 = col_i * col_w, (col_i + 1) * col_w
            cell = extract_cell(rows, bpp, x0, y0, x1, min(y1, h))
            frame = to_canvas(cell)
            if row_i == 0:
                name = f"idle_{d}.png"
            else:
                name = f"walk_{d}_{row_i - 1}.png"
            path = OUT / name
            write_png(path, frame)
            write_import(path)
            names.append(name)
    print(f"source {src} {w}x{h}")
    print(f"sliced {len(names)} frames -> {OUT}")
    print("grid: 4 cols (SE SW NW NE) x 5 rows (idle + walk 0-3)")
    print("frame canvas", CANVAS_W, "x", CANVAS_H, "scale 1/" + str(SCALE))


if __name__ == "__main__":
    main()
