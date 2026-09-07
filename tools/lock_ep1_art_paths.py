#!/usr/bin/env python3
"""Copy Pass 2 slices into the Art Director lock paths (jada/pass2, tiles/diner)."""

from __future__ import annotations

import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
JADA = ROOT / "godot" / "assets" / "jada"
PASS2 = JADA / "pass2"
TILES = ROOT / "godot" / "assets" / "tiles"
PROPS = ROOT / "godot" / "assets" / "props"
DINER = TILES / "diner"

IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://{uid}"
path="res://.godot/imported/{name}.png-{digest}.ctex"
metadata={{
"vram_texture": false
}}

[deps]

source_file="{res}"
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


def write_import(path: Path, res_dir: str) -> None:
    dest = path.with_suffix(".png.import")
    if dest.exists():
        return
    name = path.stem
    digest = f"ad{name}iso"[0:22]
    uid = "a" + "".join(ch for ch in name if ch.isalnum())[:14].ljust(14, "0")
    dest.write_text(
        IMPORT.format(uid=uid, name=name, digest=digest, res=f"{res_dir}{path.name}"),
        encoding="utf-8",
    )


def copy_png(src: Path, dest: Path, res_dir: str) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dest)
    write_import(dest, res_dir)


def main() -> None:
    PASS2.mkdir(parents=True, exist_ok=True)
    DINER.mkdir(parents=True, exist_ok=True)

    # Idle 4-dir
    for d in ("se", "ne", "sw", "nw"):
        copy_png(JADA / f"idle_{d}.png", PASS2 / f"idle_{d}.png", "res://assets/jada/pass2/")

    # Canonical 16: idle 4 + NE 4 + NW 4 + SE f0/f1 + SW f0 duplicate (+ f1 dup).
    # Extra _0 aliases keep older engine paths working.
    se0 = JADA / "walk_se_0.png"
    se1 = JADA / "walk_se_1.png" if (JADA / "walk_se_1.png").exists() else se0
    copy_png(se0, PASS2 / "walk_se_0.png", "res://assets/jada/pass2/")
    copy_png(se1, PASS2 / "walk_se_1.png", "res://assets/jada/pass2/")
    copy_png(se0, PASS2 / "walk_se_00.png", "res://assets/jada/pass2/")
    copy_png(se1, PASS2 / "walk_se_01.png", "res://assets/jada/pass2/")
    copy_png(se0, PASS2 / "walk_sw_0.png", "res://assets/jada/pass2/")
    copy_png(se0, PASS2 / "walk_sw_00.png", "res://assets/jada/pass2/")
    copy_png(se0, PASS2 / "walk_sw_01.png", "res://assets/jada/pass2/")

    for d in ("ne", "nw"):
        for i in range(4):
            src = JADA / f"walk_{d}_{i}.png"
            copy_png(src, PASS2 / f"walk_{d}_{i}.png", "res://assets/jada/pass2/")
            copy_png(src, PASS2 / f"walk_{d}_0{i}.png", "res://assets/jada/pass2/")

    for src in sorted(TILES.glob("*.png")):
        if src.name.startswith("temp_"):
            continue
        copy_png(src, DINER / src.name, "res://assets/tiles/diner/")
    for src in sorted(PROPS.glob("*.png")):
        copy_png(src, DINER / src.name, "res://assets/tiles/diner/")

    aliases = {
        "booth_double_torn": "booth_double_broken",
        "booth_single_torn": "booth_single_broken",
        "stool_tipped": "stool_snapped",
        "register_open": "register_broken",
        "vent_block": "block_broken",
    }
    for dest_name, src_name in aliases.items():
        src = DINER / f"{src_name}.png"
        if src.exists():
            copy_png(src, DINER / f"{dest_name}.png", "res://assets/tiles/diner/")

    print("pass2", len(list(PASS2.glob('*.png'))), "frames")
    print("diner", len(list(DINER.glob('*.png'))), "tiles")


if __name__ == "__main__":
    main()
