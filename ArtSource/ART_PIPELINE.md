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

## Jada — approved camera

`ArtSource/Jada/jada-iso-pass1.png` — top-down 45°, SW/SE/NE/NW. **This** sheet, not the rejected JPGs.

| Grid | Source | Sliced files |
|------|--------|--------------|
| 4 cols × 5 rows | 1536×1024 | cols SE, SW, NW, NE |
| Row 0 idle | → 48×64 | `idle_{se,sw,nw,ne}.png` |
| Rows 1–4 walk | → 48×64 | `walk_{dir}_0..3.png` |

`python3 tools/slice_jada_iso.py`  
Old `Jada_*.png` portraits = pose fallback only (point / angry / live / glam / hurt).

## Hold

- **Furniture:** not approved.
- Old diner JPG tiles are not final; floor/wall regen is coming. Keep TileMap scaffolding.
- Rejected Jada JPGs stay unused.
