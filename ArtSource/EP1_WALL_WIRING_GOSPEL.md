# Ep1 wall wiring gospel (stamp constants)

Source of truth for live OO walls matching Art’s cream+green iso slices.
Supervisor turns this into standing workflow — do not invent densify / stretch paths.

## Art inputs (soft bounce)

| Path | Canvas | Opaque face (mid) | Role |
|------|--------|-------------------|------|
| `godot/assets/tiles/diner/wall_se.png` | 64×80 | **45px** raw / **~48px** after 3px bleed | SE straight |
| `godot/assets/tiles/diner/wall_sw.png` | 64×80 | **46px** raw / **~49px** after bleed | SW straight |
| `godot/assets/tiles/diner/wall_corner_in.png` | 64×80 | **64px** full | North corners |
| `godot/assets/tiles/diner/wall_corner_out.png` | 64×80 | **64px** full | South corners |
| `door_se` / `window_se` | 64×80 | **45px** | Face specials |

Runtime `_tex()` prefers `res://assets/tiles/diner/` over older `res://assets/tiles/wall_*.png` (~40px faces — do not use).

**mac8 remeasure (full seal + `fix_alpha_border=false` + 3px bleed):** raw mid-face still **45px**; sealed runtime dump **48px** (x≈16..63). Near-black face columns = 0 after seal. Do **not** full-fill iso cutout gutters (squares off the parallelogram).

## Winning stamp formula

```gdscript
const WALL_OPAQUE_FACE_PX := 42.0
const WALL_STAMP_STEP := WALL_OPAQUE_FACE_PX / 64.0  # 0.65625
const WALL_NATIVE_SCALE := 1.0
const WALL_CORNER_CLEAR := 0.55  # straights skip this close to corner cells
```

- **Over-abut:** step `42/64` vs ~48px bled face ≈ 6px opaque-on-opaque — targets asphalt V-gaps.
- Probed `40/64` same pass: slightly tighter V-close, heavier picket/stacked fins → **land on 42**.
- **Do NOT** densify `0.25` (green serrated comb) or `WALL_FIT_PX` stretch.
- **Corners dominate:** straights skip `WALL_CORNER_CLEAR` of corner cells (`<=`); corners placed **last** with mount-root `z_index=1`.
- Door/window once on nearest fractional stamp (+ integer fallback).
- Scale identity for 64-wide slices. Filter nearest. Modulate white.

## Seal + import (required with the step)

1. **`_seal_wall_texture`** — (a) recolor **all** near-black face pixels (incl. cornice) to neighboring cream/green; skip iso foot tip `y>=h-8`; (b) **3px horizontal bleed** into transparent margin only (not full cutout fill).
2. **`fix_alpha_border=false`** on diner wall `.import` files. `true` ate ~5px opaque (45→40) via CompressedTexture2D.
3. **`_load_png(..., prefer_raw=wall)`** — if imported opaque width `< 44`, fall back to raw `Image.load` of the PNG.

## Placement map (`_place_wall_ring`)

- North/south (`±gy`): `wall_se` along `+gx` @ `WALL_STAMP_STEP`, skipping `WALL_CORNER_CLEAR` of ends
- West/east (`±gx`): `wall_sw` along `+gy` @ `WALL_STAMP_STEP` (east flipped), same clear
- NW/NE: `wall_corner_in` · SW/SE: `wall_corner_out` (after straights, z-bump)
- Specials: `window_se` @ gx≈3 + kitchen window; `door_se` @ `DOOR_X` south (non-solid)

## Root cause (one paragraph)

Art’s 64×80 diner slices look correct alone, but live picket V-seams came from **under-abutted stamps plus damaged pixels**: opaque mid-face is only ~45px on a 64 canvas (iso cutout + transparent gutters), Godot’s `fix_alpha_border` import further ate ~5px, and edge-only `_seal_wall_texture` left interior/cornice near-black columns. mac7 fixed seal+import and stepped `45/64`, but exact gutter-close still left asphalt V-notches and stamps within ~0.34 of corner cells double-stacked jagged iso feet. mac8: over-abut `42/64` + 3px bleed + `WALL_CORNER_CLEAR=0.55` + corners last/z-bump. **Soft:** dense fractional stamps still read more “panel segments” than Art’s continuous cream corner — further gains likely need Art fuller faces or a non-stamp hull, not densify/`WALL_FIT`.

## Soft notes

- Legacy `godot/assets/tiles/wall_*.png` remain fallback-only.
- BarSlab is polygon fill (counter fins hidden) — separate from outer wall abut.
- Cream band in `wall_se` is two-tone dither (244/222), not a flat Art-reference cream; joins can still flash shade lines even when asphalt is closed.
- If Art later fills a wider opaque face **without** losing the iso cutout silhouette, raise `WALL_OPAQUE_FACE_PX` toward measured face and relax clear.
- Pass2 Jada / opacity freeze unchanged this pass.
