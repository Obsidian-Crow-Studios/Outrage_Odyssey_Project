# Ep1 walls — TileSet / TileMap (mac12)

Jeremias HARD LOCK: **no volume painting.** mac11 `_place_wall_fill` sealed cream+green hull is parked. Live Ep1 diner walls are TileSet atlas spans on `World/Walls` TileMapLayers.

Visual targets: `EP1_DINER_LAYOUT_LOCK` + `EP1_STREET_HULL_CALLOUT`.
Pass2 Jada sheets + staff `modulate.a=1` + 64×32 floors: untouched.

## Parked

- `_place_wall_fill()` only calls `_clear_wall_fill()` (hides leftover `WallFill` polygons).
- Per-cell 64×80 `wall_se` / `wall_sw` / corners / door / window still stamp at `WALL_STAMP_STEP 1.0` for QC `kitchen_l` + collision, then `_hide_envelope_wall_sprites()`. They are **not** the visible hull.
- Envelope kit (roof cap, HVAC, south door, lanterns) stays on top of the tile hull (`Envelope` z=-4, `Walls` z=-5).

## Why 64×80 on a 64×32 diamond pickets

Iso pitch is `(32,16)`. A native `wall_se` / `wall_sw` canvas is one cell: cream fills a screen-up extrusion of that cell’s diamond edge. Stamping one module per ring cell (mac9) makes a **picket** — each cream top is a separate 64px-wide slab, so the silhouette stairs.

Godot 4.7 autotile / terrain of those same 64×80 modules cannot un-picket the top: the art per cell has no continuous iso rail to blend. Horizontal *screen-axis* strip tiles would still stair, because the iso edge is diagonal.

**What works:** one parallelogram per wall face, painted along N diamond edges (`paint_wall_span`, same cream/green as `paint_wall()` — not Imagine). Continuous cream top + aligned green band in a single bitmap.

**TileMap `set_cell` of that span** (atlas region = full PNG, tile_size 64×32) fights `texture_origin`: a 14-cell-wide tile is not one Diamond-Down occupant. First mac12 capture floated west and dropped south.

**Ship placement:** each face is a `TileMapLayer` with an isometric 64×32 TileSet whose atlas *is* the span PNG (so the hull is a TileSet resource). The span is drawn as a `Sprite2D` child (`centered=false`) with pixel **anchor** = start-cell diamond center. Equivalent 2D tile placement; occupancy mapping is the hidden integer ring.

## TileSet layout

Runtime: `diner_level.gd` `_place_wall_tilemap()` / `_add_span_layer()`.
Art: `godot/assets/tiles/diner/wall_span_{north,south,west,east,kitchen}.png` from `tools/build_diner_wall_spans.py`.

| Layer | Tile | Axis | Cells | Canvas | Start cell | Anchor (px) |
|-------|------|------|-------|--------|------------|-------------|
| North | `wall_span_north` | SE +gx | 14 | 504×312 | `(-1,-1)` | `(32, 64)` |
| South | `wall_span_south` | SE +gx | 14 | 504×284 | `(-1, 10)` | `(32, 36)` |
| West | `wall_span_west` | SW +gy | 12 | 472×280 | `(-1,-1)` | `(416, 64)` |
| East | `wall_span_east` | SW +gy | 12 | 472×280 | `(12,-1)` | `(416, 64)` |
| Kitchen | `wall_span_kitchen` | SW +gy | 2 | 152×120 | `(8,0)` | `(96, 64)` |

- TileSet: `TILE_SHAPE_ISOMETRIC`, `TILE_LAYOUT_DIAMOND_DOWN`, `tile_size=(64,32)`, one atlas source = full span PNG.
- SE first diamond N-tip at texture x=32. SW first diamond is on the **right** (`origin_x = n_cells*32`); span grows left/down with +gy.
- **Do not `flip_h` the east span.** Per-cell east used flipped `wall_sw`; flipping a 12-cell strip mirrors the along-wall axis and throws the strip off the ring. East is the same SW painter as west, unflipped, pinned to `(FLOOR_W,-1)`.
- South `wall_h=20` (dollhouse cutaway) + door hole at cell index 7 (`gx=6` from start `gx=-1`). Booths stay visible through the short sill, not a painted volume.
- Filter nearest. No `_seal_wall_texture` on spans (not in `WALL_IDS`).

## Stamp rules (do / don’t)

- **Do** replace span PNGs in Aseprite at the exact sizes above (see cut brief).
- **Do** keep the hidden integer ring for QC + blockers.
- **Do not** re-enable `_place_wall_fill` volume paint.
- **Do not** show per-cell 64×80 stamps as the hull.
- **Do not** UV-band iso-tile rows (mac10).
- **Do not** Imagine-reroll style; cream/green must match existing `wall_se` / `wall_sw`.

## Aseprite cut brief (Art / Jeremias’s Mac)

Aseprite.app is on the Mac. Agent wires TileSet; Art recuts these files in place (same names, nearest, RGBA, transparent outside the parallelogram).

Same iso 2:1 as `paint_wall()`: SE edge N(32,0)→E along +gx; SW edge N→W along +gy. Extrude inward 16px, rise `wall_h` screen-up. Cream above a black rail; green wainscot below (~0.42 of rise). No vertical end-caps.

| File | Size | `wall_h` | Notes |
|------|------|----------|-------|
| `godot/assets/tiles/diner/wall_span_north.png` | **504×312** | 48 | SE, 14 cells |
| `godot/assets/tiles/diner/wall_span_south.png` | **504×284** | 20 | SE, 14 cells; door hole cell **7** (0.22–0.78 of that module, rise < 0.82) |
| `godot/assets/tiles/diner/wall_span_west.png` | **472×280** | 48 | SW, 12 cells; first module on the **right** |
| `godot/assets/tiles/diner/wall_span_east.png` | **472×280** | 48 | Same geometry as west (unflipped). Inner-face lighting may differ. |
| `godot/assets/tiles/diner/wall_span_kitchen.png` | **152×120** | 48 | SW, 2 cells; first module on the **right** |

Anchor pixels (diamond center of start cell) must stay:

- SE: `(32, wall_h + 16)`
- SW: `(n_cells * 32 + 32, wall_h + 16)`

Do not recut the 64×80 `wall_se` / `wall_sw` / corner / door / window modules for this pass (hidden ring + color match).

## Capture

`ArtSource/_delivery/f5-studio-mac12/` (`OO_CAPTURE=1 OO_CAPTURE_LAYOUT=1`):

- `OO_CAPTURE_wall_tilemap_venue.png`
- `OO_CAPTURE_wall_tilemap_north.png` / `_east.png` / `_south.png` / `_kitchen.png`
