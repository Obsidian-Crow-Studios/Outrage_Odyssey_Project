# Art pipeline (Godot diner)

Active game: `godot/` only.

## Camera lock = Pass 2

Diamond footprint, **45° / 2:1 iso**, character facings **SW / SE / NE / NW**.

## Shipped now

Iso **floors + walls** from `ArtSource/tilesets/diner-iso-walls-floors.png`.

Slice / grid (matches `IsoHelper` 64×32):

| Row | Cells | Pixel size | Names |
|-----|-------|------------|-------|
| 1 floors | 5 | **64×32** | `floor_a` orange checker, `floor_b` cream checker, `floor_dirty` spill, `floor_mat` green-border rug, `floor_sidewalk` grey |
| 2 walls | 6 | **64×80** (48px rise + 32px diamond) | `wall_sw`, `wall_se`, `wall_corner_in`, `wall_corner_out`, `door_se`, `window_se` |

Door/window are SE only. Flip in engine (`flip_h`) for SW.

Rebuild / re-slice: `python3 tools/build_diner_iso_tiles.py`

Imported under `godot/assets/tiles/` as PNG, nearest-neighbor
(`project.godot` `textures/canvas_textures/default_texture_filter=0`).

## Jada — approved Pass 2 wire

Two sheets only: `jada-pass2-4dir.png` + `jada-walk-ne-nw.png`.

| Sheet | Grid | Use |
|-------|------|-----|
| 4-dir | 2×4, 1536×1024 | Top idle SW/NW/SE/NE. Bottom walk SW + SE. Ignore last two bottom cells. |
| NE/NW walk | 2×4, 1536×1024 | Top walk NE 0–3. Bottom walk NW 0–3. |

`python3 tools/slice_jada_pass2.py` → 48×64 PNGs, nearest-neighbor.  
Old portraits = pose fallback only. Do not flatten to Pass 1.

## Furniture — approved

`ArtSource/tilesets/diner-iso-furniture.png` (3 rows, SE-biased).
`python3 tools/slice_diner_furniture.py` → `godot/assets/props/`.
SW twins via `flip_h`. Empty table and condiment table stay separate.

## Kit

Floors/walls + furniture + Jada Pass 2 (idle 4-dir, walk SW/SE + NE/NW). Do not flatten Jada.
