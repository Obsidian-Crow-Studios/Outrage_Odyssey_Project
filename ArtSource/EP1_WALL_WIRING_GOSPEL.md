# Ep1 wall wiring gospel (stamp constants)

Source of truth for live OO walls matching Art’s cream+green iso slices.
Supervisor turns this into standing workflow — do not invent densify / stretch paths.

## Art inputs (soft bounce)

| Path | Canvas | Opaque face (mid) | Role |
|------|--------|-------------------|------|
| `godot/assets/tiles/diner/wall_se.png` | 64×80 | **45px** (x≈19..63) | SE straight |
| `godot/assets/tiles/diner/wall_sw.png` | 64×80 | **46px** (x≈0..45) | SW straight |
| `godot/assets/tiles/diner/wall_corner_in.png` | 64×80 | **64px** full | North corners |
| `godot/assets/tiles/diner/wall_corner_out.png` | 64×80 | **64px** full | South corners |
| `door_se` / `window_se` | 64×80 | **45px** | Face specials |

Runtime `_tex()` prefers `res://assets/tiles/diner/` over older `res://assets/tiles/wall_*.png` (~40px faces — do not use).

## Winning stamp formula

```gdscript
const WALL_OPAQUE_FACE_PX := 45.0
const WALL_STAMP_STEP := WALL_OPAQUE_FACE_PX / 64.0  # 0.703125 ≈ 19px canvas overlap
const WALL_NATIVE_SCALE := 1.0
```

- **Abut:** step `45/64` closes transparent side margins between cells.
- **Do NOT** densify `0.25` (green serrated comb) or `WALL_FIT_PX` stretch.
- Corners on **integer** cells once; door/window once on nearest fractional stamp (+ integer fallback).
- Scale identity for 64-wide slices. Filter nearest. Modulate white.

## Seal + import (required with the step)

1. **`_seal_wall_texture`** — recolor **all** near-black face pixels (incl. cornice tips) to neighboring cream/green; skip only iso foot tip. Edge-only seal left interior black columns that stamped as picket V-seams.
2. **`fix_alpha_border=false`** on diner wall `.import` files. `true` ate ~5px opaque (45→40) via CompressedTexture2D.
3. **`_load_png(..., prefer_raw=wall)`** — if imported opaque width `< 44`, fall back to raw `Image.load` of the PNG.

## Placement map (`_place_wall_ring`)

- North/south (`±gy`): `wall_se` along `+gx` @ `WALL_STAMP_STEP`
- West/east (`±gx`): `wall_sw` along `+gy` @ `WALL_STAMP_STEP` (east flipped)
- NW/NE: `wall_corner_in` · SW/SE: `wall_corner_out`
- Specials: `window_se` @ gx≈3 + kitchen window; `door_se` @ `DOOR_X` south (non-solid)

## Root cause (one paragraph)

Art’s 64×80 diner slices look correct alone, but live picket V-seams came from **under-abutted stamps plus damaged pixels**: opaque mid-face is only ~45px on a 64 canvas (transparent gutters), Godot’s `fix_alpha_border` import further ate ~5px, and edge-only `_seal_wall_texture` left interior/cornice near-black columns that read as vertical seams when stamped at step 1.0. Corners were already wired; the fix is fractional abut (`45/64`) + full-face seal + healthy import/raw fallback — not densify spam or WALL_FIT stretch.

## Soft notes

- Legacy `godot/assets/tiles/wall_*.png` remain fallback-only.
- BarSlab is polygon fill (counter fins hidden) — separate from outer wall abut.
- If Art later fills the full 64px opaque face **and** drops near-black grooves/cornice tips, `WALL_STAMP_STEP` can return to `1.0`.
- Pass2 Jada / opacity freeze unchanged this pass.
