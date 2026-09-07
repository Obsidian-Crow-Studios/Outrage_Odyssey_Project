# Art pipeline (Godot diner)

Active game: `godot/` only.

## Camera lock = Pass 2

Diamond footprint, **45° / 2:1 iso**, character facings **SW / SE / NE / NW**.

## Shipped now

Iso **floors + walls** from `ArtSource/tilesets/diner-iso-walls-floors.png`.

Slice / grid (matches `IsoHelper` 64×32):

| Row | Cells | Pixel size | Names |
|-----|-------|------------|-------|
| 1 floors | 5 | **64×32** | `floor_a` orange checker, `floor_b` cream checker, `floor_dirty` spill, `floor_mat` green-border rug, `floor_sidewalk` grey |
| 2 walls | 6 | **64×80** (48px rise + 32px diamond) | `wall_sw`, `wall_se`, `wall_corner_in`, `wall_corner_out`, `door_se`, `window_se` |

Door/window are SE only. Flip in engine (`flip_h`) for SW.

Rebuild / re-slice: `python3 tools/build_diner_iso_tiles.py`

Imported under `godot/assets/tiles/` as PNG, nearest-neighbor
(`project.godot` `textures/canvas_textures/default_texture_filter=0`).

## Jada — approved Pass 2 wire

Two sheets only: `jada-pass2-4dir.png` + `jada-walk-ne-nw.png`.

| Sheet | Grid | Use |
|-------|------|-----|
| 4-dir | 2×4, 1536×1024 | Top idle SE/NE/SW/NW. Bottom walk SE 0–1 (`flip_h` for SW). Ignore last two bottom cells. |
| NE/NW walk | 2×4, 1536×1024 | Top walk NE 0–3. Bottom walk NW 0–3. |

`python3 tools/slice_jada_pass2.py` → 48×64 PNGs, nearest-neighbor.  
Desktop lock also ships `jada_walk_se_00..03` and `jada_walk_sw_00..03` in `godot/assets/jada/pass2/`. Engine prefers those names; older `walk_se_*` remains fallback.  
Old portraits are unused in-world. Do not flatten to Pass 1.

## NPC — waiter / manager / rival / thief / security

`godot/assets/npc/` — 28 frames: waiter idle+walk_f0 4dir, manager idle 4dir, rival idle+walk_f0 4dir, thief idle 4dir, security idle 4dir.

Names: `{role}_idle_{dir}.png`, `{role}_walk_{dir}.png` (f0). `IsoFrames` strips leftover iso diamond guides in the foot box. Missing files fall back to `godot/assets/npcs/*.png` placeholders.

## Furniture — approved

`ArtSource/tilesets/diner-iso-furniture.png` (3 rows, SE-biased).
`python3 tools/slice_diner_furniture.py` → `godot/assets/props/`.
SW twins via `flip_h`. Empty table and condiment table stay separate.

## Broken furniture — Jada Outburst (Heat 100)

`ArtSource/tilesets/diner-iso-furniture-broken.png` (3 rows, SE-biased).
`python3 tools/slice_diner_furniture_broken.py` → `godot/assets/props/`.

1:1 in-place swaps (same diamond; debris stays inside the cell):
torn booths, cracked standing table, cracked L/short counters, hatch, register-on-block, small block.

Not 1:1 — spawn as extra outburst props (do not replace the intact cell):
toppled table, fallen chair, snapped stool, shattered glass, spilled plate/cup, flat menu, dumped plant.

SW twins via `flip_h`. Diner stays playable (aisle + door kept clear).

## Kit

Floors/walls + intact furniture + broken outburst set + Jada Pass 2 (idle 4-dir, walk SW/SE + NE/NW). Do not flatten Jada.

## Audio

Nine diner SFX one-shots on the **default bus** (`godot/assets/sfx/sfx_*.wav`). No extra buses.
`GameAudio` wires those exact filenames. Missing files stay silent.

Sound Engineer audit (16-bit mono 44.1 kHz): `sfx_interact_slight.wav` ~95ms sour slight with more body; `sfx_outburst_smash.wav` ~0.45s furniture crash.

BGM loops: `godot/assets/music/bgm_*.wav` (14 stems). Title on main menu; diner via `play_venue(1)` → `bgm_venue_01_diner.wav`.
Venues 2–10: `GameAudio.play_venue(episode_id)` (`bgm_venue_02_hotel` … `bgm_venue_10_club`). Not playable levels yet.
Rival focus-steal swaps in `bgm_rival_midboss` and restores the venue bed on defeat.
`bgm_final_boss` is hooked for ep10. `bgm_ending` plays on diner Venue Dominated recap.
Going Live ducks BGM −6 dB.
