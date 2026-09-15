# EP1 Clean Re-Cut Note

**Date:** 2026-09-15  
**Branch intent:** `studio/ep1-plate-match`  
**Scope:** CLEAN RE-CUTS ONLY — no Imagine, no style redesign, no recolor of locked art.

## Walls → 64×80 RGBA

Generated via `tools/build_diner_iso_tiles.py` `paint_wall()` (cream upper + dark green lower, iso 2:1 @ 26.565°, diamond feet flush with 64×32 floor module). **Not** naive-stretched from oversized gospel slices (194×273 etc.).

| File | Size | Notes |
|------|------|-------|
| `wall_se.png` | 64×80 | SE face |
| `wall_sw.png` | 64×80 | SW face |
| `wall_corner_in.png` | 64×80 | Interior corner |
| `wall_corner_out.png` | 64×80 | Outer corner |
| `wall_door_se.png` | 64×80 | SE door opening |
| `wall_window_se.png` | 64×80 | SE window |

**Aliases (same pixels):** `wall_corner.png`, `wall_corner_inner.png` → corner_in; `wall_corner_outer.png` → corner_out; `wall_door.png` / `door_se.png` → door_se; `wall_window.png` / `window_se.png` → window_se.

Alpha: punched; dark RGB cleared in `a=0`. No opaque black end-cap columns beyond intentional chunky outline from the painter.

**Optional master strip:** `ArtSource/tilesets/diner-iso-walls-64x80-strip.png` — 6×(64×80) + 8px gutters (440×96).

**Drop:** `godot/assets/tiles/diner/` (replace oversized gospel wall slices).

## Waiter + Manager → 128×240

Re-celled from existing bounce PNGs onto uniform 128×240 RGBA. Shared foot baseline (bottom-center, ≥2px transparent pad). Black fringe punched to `(0,0,0,0)`. Nearest-neighbor only when downscaling to fit.

| Set | Count | Cell |
|-----|-------|------|
| `waiter_idle_{dir}.png` + `waiter_walk_{dir}_f0.png` | 16 | 128×240 |
| `manager_idle_{dir}.png` + `manager_walk_{dir}_f0.png` | 16 | 128×240 |

Dirs: n ne e se s sw w nw.

**Drop:** `godot/assets/npc/`

## Jada 8-dir + smash

| Set | Cell | Files |
|-----|------|-------|
| `jada_idle_{dir}.png` | **96×224** | 8 |
| `jada_walk_{dir}_f0.png` | **96×224** | 8 |
| `jada_smash_se_00..04.png` | **256×288** | 5 |

Uniform canvas, shared foot baseline, ≥2px pad, punched fringe. Nearest-neighbor downscale only when content exceeded cell.

**Drop:** `godot/assets/jada/pass2/`

## ArtSource masters re-exported RGBA

RGB black-matte masters punched to real alpha:

- `ArtSource/Jada/jada-8dir-idle-walk.png`
- `ArtSource/npc/waiter-8dir-idle-walk.png`
- `ArtSource/npc/manager-8dir-idle-walk.png`
- `ArtSource/actions/jada-smash-kick-se.png`

## LEFT ALONE (do not overwrite)

- Pass2 wire `godot/assets/jada/pass2/idle_*.png` / `walk_*` at **48×64**
- Floor tiles `godot/assets/tiles/diner/floor_*.png` at **64×32** (already correct; generator can rebuild but was **not** used to replace)
- Portrait `godot/assets/jada/Jada*.png`
- Placeholder `godot/assets/npcs/*.png`
- Oversized gospel HD sheet `diner-iso-walls-floors.png` (1536×1024) kept as reference; module strip is the clean wall master

## Pack

`ep1-clean-recuts.tgz` at project root — extract over project with paths above.
