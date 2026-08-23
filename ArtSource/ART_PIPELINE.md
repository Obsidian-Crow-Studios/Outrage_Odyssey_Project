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

## Hold

- **Jada:** do not wire as final. Pass 1 portraits in `godot/assets/jada/` are TEMP only.
- **Furniture:** not approved. Diner enclosure is walls + doorway + two floor types only.
- Attached Pass 1 JPG sheets (`jada-sheet.jpg`, old ortho tileset) are **not approved**.

## Incoming

Full Jada 4-dir sheet in Pass 2 language (SW/SE/NE/NW, diamond under each sprite).
Then furniture (same iso).
