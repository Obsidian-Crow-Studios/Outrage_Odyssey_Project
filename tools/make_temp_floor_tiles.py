#!/usr/bin/env python3
"""Write TEMP 64x32 iso floor diamonds (same colors as IsoHelper). Not final art."""

from __future__ import annotations

import struct
import zlib
from pathlib import Path

W, H = 64, 32
# IsoHelper.make_floor_tile colors
FLOOR_A = (184, 140, 97, 255)  # 0.72, 0.55, 0.38
FLOOR_B = (158, 115, 77, 255)  # 0.62, 0.45, 0.30
CLEAR = (0, 0, 0, 0)


def inside_diamond(x: int, y: int) -> bool:
    # 2:1 diamond centered in the cell, hard edge (no AA).
    dx = abs((x + 0.5) - W / 2.0) / (W / 2.0)
    dy = abs((y + 0.5) - H / 2.0) / (H / 2.0)
    return dx + dy <= 1.0


def pixels(color: tuple[int, int, int, int]) -> list[list[tuple[int, int, int, int]]]:
    rows = []
    for y in range(H):
        row = []
        for x in range(W):
            row.append(color if inside_diamond(x, y) else CLEAR)
        rows.append(row)
    return rows


def write_png(path: Path, rows: list[list[tuple[int, int, int, int]]]) -> None:
    height = len(rows)
    width = len(rows[0])
    raw = b"".join(b"\x00" + bytes(c for px in row for c in px) for row in rows)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(
        b"IEND", b""
    )
    path.write_bytes(png)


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


def write_import(path: Path, uid: str, digest: str) -> None:
    name = path.stem
    path.with_suffix(".png.import").write_text(
        IMPORT_TEMPLATE.format(uid=uid, name=name, digest=digest),
        encoding="utf-8",
    )


def main() -> None:
    out = Path(__file__).resolve().parents[1] / "godot" / "assets" / "tiles"
    out.mkdir(parents=True, exist_ok=True)
    a = out / "temp_floor_a.png"
    b = out / "temp_floor_b.png"
    write_png(a, pixels(FLOOR_A))
    write_png(b, pixels(FLOOR_B))
    write_import(a, "ctempfloora0001", "a0tempfloora64x32png00")
    write_import(b, "ctempfloorb0001", "b0tempfloorb64x32png00")
    print(f"wrote {a} and {b}")


if __name__ == "__main__":
    main()
