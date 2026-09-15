# Ep1 wall wiring gospel (continuous hull)

Source of truth for live OO walls matching `EP1_DINER_LAYOUT_LOCK` + `EP1_STREET_HULL_CALLOUT`.
**Pass:** one continuous cream+green WALL, continuous top edge, no asphalt V-seams, no picket/stair-step, no vertical face seams, no white corner gap, no stray placeholder squares.

## Art inputs

| Path | Canvas | Role |
|------|--------|------|
| `godot/assets/tiles/diner/wall_span_{north,south,west,east,kitchen}.png` | see TILEMAP note | **Visible hull** (TileSet atlas spans) |
| `godot/assets/tiles/diner/wall_se.png` | 64×80 | Hidden ring + cream/green match |
| `godot/assets/tiles/diner/wall_sw.png` | 64×80 | Hidden ring + cream/green match |
| `wall_corner_in` / `wall_corner_out` / `door_se` / `window_se` | 64×80 | Hidden ring / QC only |

Runtime `_tex()` prefers `res://assets/tiles/diner/`. **Pack:** `ep1-fullface-walls.tgz`. Span recut: `ArtSource/EP1_WALL_TILEMAP_NOTE.md`.

## Winning live wiring (mac12 — TileMap)

Jeremias HARD LOCK: **no volume paint.** `_place_wall_fill()` is parked (`_clear_wall_fill` only). Visible hull is **`_place_wall_tilemap()`**: one iso-face span per wall on `World/Walls` TileMapLayers.

```gdscript
_place_wall_fill()          # PARKED — clears WallFill only
_place_wall_tilemap()       # TileSet atlas spans (the thing Jeremias grades)
_place_wall_ring(...)       # integer stamps @ WALL_STAMP_STEP 1.0 (hidden)
_place_kitchen_l(...)
_hide_envelope_wall_sprites()
```

- **Do NOT** re-enable polygon `WallFill` / `_add_sealed_face` (mac11 — locked out).
- **Do NOT** leave per-cell `wall_se` / `wall_sw` stamps visible on the diamond ring. Full-face 64×80 modules picket at iso `(32,16)` (mac9 HARD FAIL).
- **Do NOT** UV-map iso-tile row strips onto hull faces (mac10 HARD FAIL).
- **Do NOT** `TileMapLayer.set_cell` a multi-cell span as one 64×32 occupant (texture_origin fights; west floats / south drops).
- **Do NOT** `flip_h` the east span (mirrors the +gy axis).
- Hidden ring stays for QC (`kitchen_l` Sprite2D probes) + collision blockers.
- South span is short (`wall_h=20`) + door hole — dollhouse cutaway via tiles, not a painted volume.

## Seal + import (still required for the tile sample)

1. **`_seal_wall_texture`** — recolor near-black face pixels; skip iso foot tip `y>=h-8`.
2. **`fix_alpha_border=false`** on diner wall `.import` files.
3. **`_load_png(..., prefer_raw=wall)`** if imported opaque width `< 60`.

## Root cause → fix (one paragraph)

mac9 stamped full-face 64×80 tiles on every diamond-ring cell at `WALL_STAMP_STEP=1.0`. Adjacent cells are `(32,16)` apart, so each module’s cream top stairs — picket, sidewalk V-seams. mac10 UV-mapped those rows onto faces (jagged green, vertical seams, white north join). mac11 volume-paint fixed the silhouette but is **locked out**. **Fix:** one parallelogram bitmap per wall face (`wall_span_*`) in a TileSet; Sprite2D-anchor the atlas on the start-cell diamond center. Autotile of 64×80 modules cannot un-picket. See `EP1_WALL_TILEMAP_NOTE.md`.

## Soft notes

- Legacy `godot/assets/tiles/wall_*.png` remain fallback-only.
- BarSlab is polygon fill (counter fins hidden) — separate from the outer hull.
- Pass2 Jada / opacity freeze unchanged this pass.
- Floor diamonds 64×32 untouched.
