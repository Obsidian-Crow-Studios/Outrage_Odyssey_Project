# Art pipeline (Godot diner)

Active game: `godot/` only.

## Camera lock = Pass 2

Diamond footprint, **45° / 2:1 iso**, character facings **SW / SE / NE / NW**.
Same body volume; a diamond under each sprite.

**Pass 1 is a milder 3/4.** Do not flatten the diner back to it. Old portraits
and any Pass 1 sheets are TEMP stand-ins so code still runs — not the ship look.

## Not approved / do not slice as final

- Attached `jada-sheet.jpg` and `diner-tileset.jpg` are **not approved**.
- Pass 1 Jada: flat front/side (not 45°), south-only walk, phone-to-ear live, ~50k-color JPG.
- Pass 1 tiles: floor diamonds were OK as temp; walls/door/window are flat ortho;
  furniture drifted HD.

Those JPGs were **not** sliced into `godot/assets/` as gameplay art.

## Incoming (wait)

1. Full Jada 4-dir sheet in **Pass 2** language (idle + walk, SW/SE/NE/NW).
2. Iso walls + floors (diamond footprint).
3. Furniture (same iso, diamond under each prop).

Drop new source sheets here (PNG preferred). Keep pixels chunky. Transparent bg.
Nearest-neighbor import (project default). Measure cell size from the new sheet.

## Jada → `godot/assets/jada/`

| File | Use |
|------|-----|
| `idle_sw.png` `idle_se.png` `idle_ne.png` `idle_nw.png` | Idle 4-dir (Pass 2) |
| `walk_sw_0.png` … `_3.png` (same for se/ne/nw) | Walk 4-dir, 4 frames |
| `pose_point.png` `pose_angry.png` `pose_live.png` `pose_glam.png` `pose_hurt.png` | Key poses |

`player.gd` swaps these when present. No Pass 1 S/E/W/N filenames.

## Tiles → `godot/assets/tiles/`

Floor cells: **64×32** 2:1 diamonds (`IsoHelper` / TileMapLayer).
Walls and furniture may be taller; keep the footprint on that diamond.

Catalog ids: `floor_a`, `floor_b`, `floor_mat`, `wall_center`, `wall_left`,
`wall_right`, `door`, `booth_left`, `booth_right`, `booth_table`, `counter`,
`counter_end`, `register`. See `godot/scripts/tile_catalog.gd`.

TEMP floors: `temp_floor_a.png` / `temp_floor_b.png`.

## Import

- PNG only in-engine (no JPG).
- Nearest-neighbor: `project.godot` `textures/canvas_textures/default_texture_filter=0`.
