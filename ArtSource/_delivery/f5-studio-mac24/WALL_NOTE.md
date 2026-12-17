# mac24 WALL_NOTE — native iso framed bays (no UV plate warp)

**Pass:** mac24
**Hold merge** for Supervisor QC + Jeremias confirm.

## Method (allowed)
1. Silhouette gospel = `_incoming/ep1-wall-extract/diner/` (`wall_se` 194×273, `wall_sw`, door, window, corners).
2. Recolor in place to SEP7 look: cream upper (+ light brick), green-check lower, mint trim rail, reinforced vertical black posts. **No UV remap / UV-nearest / warp from `SEP7_LOCK.png`.**
3. Nearest-downscale each module to native **64×80**.
4. Wired into `godot/assets/tiles/diner/` (primary + aliases). Kept `_make_wall_tileset()` isometric Diamond Down, nearest, scale 1, texture_origin as designed for 64×80.
5. Cleared stale `.import` so Godot loaded fresh PNGs; live capture via `OO_CAPTURE=1 OO_CAPTURE_LAYOUT=1`.

## Modules
- `wall_se`, `wall_sw`
- `door_se` (+ `wall_door_se` / `wall_door`)
- `window_se` (+ `wall_window_se` / `wall_window`)
- `wall_corner_in` / `wall_corner_out` (+ inner/outer aliases)

## Banned (not used)
- UV-warp from `SEP7_LOCK` (mac23 fail)
- Continuous / span / volume WallFill
- `diner-iso-walls-64x80-strip` / floors sheet / envelope as UV donor
- densify/seal/WALL_FIT
- Imagine rerolls / painted non-iso lookalikes

## Delivery
`ArtSource/_delivery/f5-studio-mac24/` — venue / south / east / door / window (+ kitchen/north) + modules + this note.

## Self-QC
- Cells: cream-over-green-check with vertical posts inside extract iso silhouette (not axis-aligned plate UV).
- Live: TileMap one-per-diamond stamps of those modules (expected stack). Not continuous hull.

