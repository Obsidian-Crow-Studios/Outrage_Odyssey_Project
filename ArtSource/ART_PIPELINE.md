# Art pipeline (Godot diner)

Active game: `godot/` only. Engine lock: Godot **4.7** (`project.godot` features `4.7`).

## Studio art rules

These are the rules for anything that ships in the diner.

1. **True isometric only.** Walls, floors, and props are real TileSet cells cut from approved art. Approved art is CC0 or another permissive license, and the license is written down next to the file, or it is hand-drawn in Aseprite.
2. **No painted stand-ins.** Never ship painted fills, stretched art, pixels drawn by a script, or a layout built by code instead of placed cells.
3. **Every change is a pull request** with an in-engine Godot 4.7 screenshot.
4. **Nothing merges without the owner's explicit OK.**

`docs/ASSET_PROVENANCE.md` records which files on `main` (`96fc19b`) already break rule 1 or rule 2. `docs/CLEANUP_PROPOSAL.md` is a proposal only.

## Camera lock = Pass 2

Diamond footprint, **45° / 2:1 iso**, character facings **SW / SE / NE / NW**. Cardinal facings exist in the loader and still use Pass 2 frames.

## What the diner draws on main

Visible walls are the ring cells in `godot/assets/tiles/diner/ring/`, as scene tiles. See `ArtSource/EP1_DINER_LAYOUT_LOCK.md`. Volume paint is parked.

The interior checker is a TileSet built at runtime from `floor_a` / `floor_b`. Those PNGs match `tools/build_diner_iso_tiles.py` `paint_floor`, and so does `ArtSource/tilesets/diner-iso-walls-floors.png` (pixel-identical to that script's composed sheet). Sidewalk and street on screen are `Polygon2D` fills, not the exterior PNGs.

## Shipped tile modules (files, not all of them are the hull)

Iso floor and wall **modules** live under `godot/assets/tiles/` and `godot/assets/tiles/diner/`. The script that writes the floor cells and the walls-floors sheet is `python3 tools/build_diner_iso_tiles.py`. It paints pixels. It does not slice an earlier drawing. The wall module PNGs are 64×80 with a handful of colors. They are the same canvas as `paint_wall`, and they are not pixel-identical to today's function (see the provenance report).

Slice / grid the script claims (matches `IsoHelper` 64×32):

| Row | Cells | Pixel size | Names |
|-----|-------|------------|-------|
| 1 floors | 5 | **64×32** | `floor_a` orange checker, `floor_b` cream checker, `floor_dirty` spill, `floor_mat` green-border rug, `floor_sidewalk` grey |
| 2 walls | 6 | **64×80** (48px rise + 32px diamond) | `wall_sw`, `wall_se`, `wall_corner_in`, `wall_corner_out`, `door_se`, `window_se` |

Door/window modules in this table are SE only. This file has said to flip them in engine (`flip_h`) for SW.

Imported under `godot/assets/tiles/` as PNG, nearest-neighbor
(`project.godot` `textures/canvas_textures/default_texture_filter=0`).

### Conflict, not resolved

Two instructions disagree, and this pass does not pick one.

- **This file, above:** door and window are SE only. SW is `flip_h` of the SE cell.
- **The ring on `main`:** `diner_level.gd` `_wall_join_failures` (about line 1298) treats `flip_h`, `flip_v`, or any rotation on a ring sprite as a failed join. Corners and the four runs are separate cells (`corner_north`, `corner_east`, `corner_south`, `corner_west`, `se_door`, `sw_solid`, and the window cells). The script header says no stretch, flip, or rotate.

Furniture elsewhere in this file still says SW twins via `flip_h`. That sentence is about props, not about the ring corners. It is left as written.

## Jada

**Locked on `main` (PRs #38–#42).** Normal walks NE, NW, and SE are eight frames each under `godot/assets/jada/normal/`. SW walk is `flip_h` of SE. LIVE NE is eight phone-up frames under `godot/assets/jada/live/`. Standing idles SE, NE, and NW are 48×64 in `jada/normal/`. Standing SW is `flip_h` of SE. Cardinal idles stay on Pass 2. LIVE SE and LIVE SW still play the pre-lock Pass 2 cycles. Details and the unverified LIVE SE branch are in `STATUS.md`.

**Pass 2 sheets, still in the tree, no longer the only walk.**

| Sheet | Grid | Use |
|-------|------|-----|
| `ArtSource/Jada/jada-pass2-4dir.png` | 2×4, 1536×1024 | `tools/slice_jada_pass2.py` still reproduces `idle_{se,ne,sw,nw}.png` and `walk_se_0` / `walk_se_1` (48×64). The locked idles and the locked SE walk are different files and do not match these slices. |
| `ArtSource/Jada/jada-walk-ne-nw.png` | 2×4, 1536×1024 | Same slicer reproduces `walk_ne_0..3` and `walk_nw_0..3`. The locked NE/NW walks do not match these slices. |

`walk_sw_0.png`, `walk_sw_00.png`, and `walk_sw_01.png` under `godot/assets/jada/pass2/` are pixel copies of `walk_se_0`, not a flipped drawing.

8-dir Pass 2 frames (`jada_idle_{n,e,s,w,…}.png`, `jada_walk_*_f0.png`) and the SE smash frames are the 2026-09-08 drop (commit `2456b32`). They are about 15 colors. The file `ArtSource/Jada/jada-8dir-idle-walk.png` is a JPEG with a `.png` name (1280×720), so it cannot be a lossless parent. Cardinal idles and the LIVE SE/SW fallback still load the `*_f0` set.

Old `Jada_*.png` portraits are not the in-world walk. `godot/assets/jada/TEMP.md` still says that.

## NPC — waiter / manager / rival / thief / security

`godot/assets/npc/` — 32 frames: waiter and manager, idle and `walk_*_f0`, eight directions. Commit `2456b32`. Same 15-color family as the Jada 8-dir drop. `tools/make_ep1_staff.py` paints 48×64 ellipses and does **not** match these files.

`godot/assets/npcs/rival.png`, `security.png`, and `thief.png` are pixel-identical to `tools/make_diner_staff.py`.

`IsoFrames.load_npc` reads `res://assets/npc/` for the shippable waiter and manager and does not fall back to `assets/npcs/`.

## Furniture — approved sheets, sliced

`ArtSource/tilesets/diner-iso-furniture.png` (3 rows, SE-biased).
`python3 tools/slice_diner_furniture.py` reproduces the intact prop PNGs in `godot/assets/props/` and the copies under `godot/assets/tiles/diner/`.
SW twins via `flip_h`. Empty table and condiment table stay separate.

No license note is in the repo for this sheet. Under the studio rules that is unfinished until the owner writes the license or confirms the Aseprite source.

## Broken furniture — Jada Outburst (Heat 100)

`ArtSource/tilesets/diner-iso-furniture-broken.png` (3 rows, SE-biased).
`python3 tools/slice_diner_furniture_broken.py` reproduces the broken prop PNGs.

1:1 in-place swaps (same diamond; debris stays inside the cell):
torn booths, cracked standing table, cracked L/short counters, hatch, register-on-block, small block.

Not 1:1 — spawn as extra outburst props (do not replace the intact cell):
toppled table, fallen chair, snapped stool, shattered glass, spilled plate/cup, flat menu, dumped plant.

Five extra files, `diner_chair_tipped.png` and `diner_prop_*.png`, sit beside those slices. They are the 15-color drop, not the furniture slicer.

SW twins via `flip_h`. Diner stays playable (aisle + door kept clear).

## Kit

Ring walls + script-painted checker floors + intact furniture + broken outburst set + locked Jada diagonals (PRs #38–#42) + Pass 2 cardinals and LIVE SE/SW fallback. Do not flatten the locked frames back to the Pass 2 slices.

## Audio

Nine diner SFX one-shots are in git, on the **default bus** (`godot/assets/sfx/sfx_*.wav`). No extra buses.
`GameAudio` wires those exact filenames. Missing files stay silent.

Sound Engineer audit (16-bit mono 44.1 kHz): `sfx_interact_slight.wav` ~95ms sour slight with more body; `sfx_outburst_smash.wav` ~0.45s furniture crash. This pass did not re-measure the wavs.

BGM files in git: `bgm_title.wav` and `bgm_venue_01_diner.wav` only. `GameAudio` still names `bgm_venue_02_hotel` through `bgm_venue_10_club`, `bgm_rival_midboss`, `bgm_final_boss`, and `bgm_ending`. Those wavs are not in the tree. Venues 2–10 are not playable levels.

`play_venue(1)` uses `bgm_venue_01_diner.wav`. Going Live ducks BGM −6 dB (`GameAudio.LIVE_DUCK_DB`).
