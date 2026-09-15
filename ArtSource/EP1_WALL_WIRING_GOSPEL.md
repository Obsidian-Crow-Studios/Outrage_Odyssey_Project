# Ep1 wall wiring gospel (continuous hull)

Source of truth for live OO walls matching `EP1_DINER_LAYOUT_LOCK` + `EP1_STREET_HULL_CALLOUT`.
**Pass:** one continuous cream+green WALL, continuous top edge, no asphalt V-seams, no picket/stair-step.

## Art inputs (full-face — still the texture source)

| Path | Canvas | Opaque face (mid) | Role |
|------|--------|-------------------|------|
| `godot/assets/tiles/diner/wall_se.png` | 64×80 | **64px** (cols 0–63) | SE face texture |
| `godot/assets/tiles/diner/wall_sw.png` | 64×80 | **64px** (cols 0–63) | SW face texture |
| `godot/assets/tiles/diner/wall_corner_in.png` | 64×80 | **64px** full | Hidden ring / QC only |
| `godot/assets/tiles/diner/wall_corner_out.png` | 64×80 | **64px** full | Hidden ring / QC only |
| `door_se` / `window_se` | 64×80 | **64px** full | Hidden ring / QC only |

Runtime `_tex()` prefers `res://assets/tiles/diner/`. **Pack:** `ep1-fullface-walls.tgz`.

## Winning live wiring (mac10)

Visible envelope is **`_place_wall_fill()`**: four sealed hull faces + corner pillars + kitchen L stem, **textured** from cream/green bands sampled out of `wall_se` / `wall_sw`.

```gdscript
_place_wall_fill()          # continuous hull (the thing Jeremias grades)
_place_wall_ring(...)       # integer stamps @ WALL_STAMP_STEP 1.0
_place_kitchen_l(...)
_hide_envelope_wall_sprites()
```

- **Do NOT** leave per-cell `wall_se` / `wall_sw` stamps visible on the diamond ring. Full-face 64×80 modules have a rectangular cream top; stamping them at iso `(32,16)` offsets is the stair-step / picket / sawtooth (mac9 HARD FAIL).
- **Do NOT** densify `0.25`, fractional over-abut (`42/64`, `45/64`), or `WALL_FIT_PX` stretch.
- Hidden ring stays for QC (`kitchen_l` Sprite2D probes) + collision blockers.
- South face stays short (dollhouse cutaway). North/east/west are tall continuous bands.
- Filter nearest. Hull modulate white so hatch/wainscot read as Art.

## Seal + import (still required for the tile sample)

1. **`_seal_wall_texture`** — recolor near-black face pixels; skip iso foot tip `y>=h-8`.
2. **`fix_alpha_border=false`** on diner wall `.import` files.
3. **`_load_png(..., prefer_raw=wall)`** if imported opaque width `< 60`.

## Root cause → fix (one paragraph)

mac9 stamped full-face 64×80 tiles on every diamond-ring cell at `WALL_STAMP_STEP=1.0`. The upper cream is a **screen-axis rectangle** (opaque cols 0–63 on y≈8–28) sitting on an iso diamond foot. Adjacent cells are `(TILE_W/2, TILE_H/2)=(32,16)` apart, so those cream rectangles step down the iso edge — picket top, sidewalk V-seams, not the lock’s one cream band. Fractional abut / densify only made finer fins. **Fix:** keep the tiles, but use them as repeating cream+green **band textures** on a continuous hull (`WallFill`). Silhouette matches STREET+HULL; hatch matches Art.

## Soft notes

- Legacy `godot/assets/tiles/wall_*.png` remain fallback-only.
- BarSlab is polygon fill (counter fins hidden) — separate from the outer hull.
- Pass2 Jada / opacity freeze unchanged this pass.
- Floor diamonds 64×32 untouched.
