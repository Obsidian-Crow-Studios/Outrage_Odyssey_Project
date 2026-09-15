# Ep1 wall wiring gospel (stamp constants)

Source of truth for live OO walls matching Art’s cream+green iso slices.
Supervisor turns this into standing workflow — do not invent densify / stretch paths.

## Art inputs (full-face soft bounce — mac9)

| Path | Canvas | Opaque face (mid) | Role |
|------|--------|-------------------|------|
| `godot/assets/tiles/diner/wall_se.png` | 64×80 | **64px** (cols 0–63) | SE straight |
| `godot/assets/tiles/diner/wall_sw.png` | 64×80 | **64px** (cols 0–63) | SW straight |
| `godot/assets/tiles/diner/wall_corner_in.png` | 64×80 | **64px** full | North corners |
| `godot/assets/tiles/diner/wall_corner_out.png` | 64×80 | **64px** full | South corners |
| `door_se` / `window_se` | 64×80 | **64px** full | Face specials |

Runtime `_tex()` prefers `res://assets/tiles/diner/` over older `res://assets/tiles/wall_*.png` (~40px faces — do not use).

**Pack:** `ep1-fullface-walls.tgz` · note `ArtSource/EP1_FULLFACE_WALLS_NOTE.md`.
No transparent side gutters, no near-black vertical grooves/cornice columns on straights.
Diamond feet stay iso-cut (do **not** full-fill foot silhouette).

## Winning stamp formula (gospel)

```gdscript
const WALL_STAMP_STEP := 1.0
const WALL_NATIVE_SCALE := 1.0
```

- **Full-face abut:** mid-face opaque 0–63 = 64px matches `TILE_W`. Step **1.0** places one panel per grid cell — continuous cream+green like Art / Jeremias corner look.
- **Do NOT** fractional over-abut (`42/64`, `45/64`) — those were hacks for ~45px guttered faces.
- **Do NOT** densify `0.25` (green serrated comb) or `WALL_FIT_PX` stretch.
- **Corners integer:** `wall_corner_in` / `wall_corner_out` on ring corners, placed **last** with mount-root `z_index=1`.
- Door/window **once** on matching integer stamp (+ integer fallback).
- Scale identity for 64-wide slices. Filter nearest. Modulate white.

## Seal + import (still required)

1. **`_seal_wall_texture`** — recolor **all** near-black face pixels (incl. cornice) to neighboring cream/green; skip iso foot tip `y>=h-8`. **No side-bleed** (full-face art has no gutters to grow into).
2. **`fix_alpha_border=false`** on diner wall `.import` files. `true` historically ate opaque face via CompressedTexture2D.
3. **`_load_png(..., prefer_raw=wall)`** — if imported opaque width `< 60`, fall back to raw `Image.load` of the PNG.

## Placement map (`_place_wall_ring`)

- North/south (`±gy`): `wall_se` along `+gx` @ `WALL_STAMP_STEP` (1.0), skipping corner cells
- West/east (`±gx`): `wall_sw` along `+gy` @ `WALL_STAMP_STEP` (east flipped), same
- NW/NE: `wall_corner_in` · SW/SE: `wall_corner_out` (after straights, z-bump)
- Specials: `window_se` @ gx=3 + kitchen window; `door_se` @ `DOOR_X` south (non-solid)

## Root cause → fix (one paragraph)

Art’s older 64×80 diner slices looked correct alone, but live picket V-seams came from **under-abutted stamps on ~45px opaque faces** (iso cutout + transparent gutters), Godot’s `fix_alpha_border` eating more opaque, and near-black face columns. mac7/mac8 over-abutted (`45/64` then `42/64`) + 3px bleed closed asphalt V-notches but still read as panel segments / densify fins vs Art’s continuous cream corner. **mac9 Art delivered full-face 64px opaque cream+green** (`ep1-fullface-walls.tgz`). Gospel is now **`WALL_STAMP_STEP := 1.0`** + **`WALL_NATIVE_SCALE := 1.0`**, drop fractional abut / side-bleed, keep near-black seal + `fix_alpha_border=false`. Success: continuous cream+green like Art slices / Jeremias corner — not picket V-seams or densify fins.

## Soft notes

- Legacy `godot/assets/tiles/wall_*.png` remain fallback-only.
- BarSlab is polygon fill (counter fins hidden) — separate from outer wall abut.
- Cream band in `wall_se` may still be two-tone dither; joins can flash shade lines even when asphalt is closed.
- Pass2 Jada / opacity freeze unchanged this pass.
- If Art regresses to guttered faces, do **not** densify/`WALL_FIT` — restore measured-face step only as a temporary, then bounce Art again.
