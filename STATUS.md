# Status (2026-12-03)

**Open this in Cursor: `main`.** This note describes `main` at `96fc19b` (merge of PR **#42**, 2026-12-02). It replaces the 2026-09-08 note that still pointed at the Episode 1 rebuild on PR **#8**.

**Engine:** Godot **4.7**. `godot/project.godot` sets `config/features` to `4.7` and GL Compatibility. The README still names Desktop **4.7.1**. This pass did not launch a Godot binary, so the patch build on a given machine is **UNVERIFIED**.

Episode 1 is the playable diner. The frozen interaction card is `godot/scripts/ep1_diner_card.gd` (Neutral +10, Escalate +25 and Going Live, Extreme +40 and Going Live, Viral 60, Outburst 100 for 15s, held loot 3, HP 100, win = 3 escalations / $100 stolen / 1 Outburst / 0 recoveries). Cast in `diner_level.gd` is Jada, bartender (top-left staff side, gx 1..3, gy 0), register attendant, kitchen worker, and manager. Rival, thief, security, FOCUS STOLEN, and Flavor B stay off the card.

## Jada on main

Locked diagonals play from committed PNGs. `godot/scripts/player.gd` loads those bytes as-is (`_load_locked_png`). Cardinal movement still uses the Pass 2 names.

| Pose | Files on `main` | How it plays |
|------|-----------------|--------------|
| Normal walk NE | `godot/assets/jada/normal/jada_normal_walk_ne_01.png` … `_08.png` (8 frames, 64×64) | `walk_ne`. PR **#39**. |
| Normal walk NW | `jada_normal_walk_nw_01.png` … `_08.png` (8 frames, 64×64) | `walk_nw`. PR **#38**. |
| Normal walk SE | `jada_normal_walk_se_01.png` … `_08.png` (8 frames, 64×64) | `walk_se`. PR **#42**. |
| Normal walk SW | no SW file | `flip_h` of the SE cycle. PR **#42**. |
| LIVE walk NE | `godot/assets/jada/live/jada_live_walk_ne_01.png` … `_08.png` (8 frames, 64×64, phone-up) | `walk_live_ne` only while moving, pose is live, facing is NE. PR **#40**. |
| Standing idle SE / NE / NW | `jada_normal_idle_se.png`, `_ne.png`, `_nw.png` (48×64) | PR **#41**. |
| Standing idle SW | no SW file | `flip_h` of the SE idle. PR **#41**. |
| Cardinal idles N / E / S / W | `godot/assets/jada/pass2/jada_idle_{n,e,s,w}.png` | Still Pass 2. `LOCKED_IDLE_FILES` has no cardinals. Comment in `player.gd` lines 85–87. |

PRs **#36** and **#37** are closed drafts and are not in the history of `main`. #36 was an earlier LIVE NE attempt; #37 was an earlier NW attempt. The frames that shipped are **#38**, **#39**, **#40**, **#41**, and **#42**.

LIVE SE and LIVE SW on `main` are the pre-lock cycles `walk_live_se` and `walk_live_sw`, built from `IsoFrames.load_jada_walk` before the locked SE cycle replaces normal SE (`player.gd` lines 80–83 and 399–434). Those loaders prefer `jada_walk_{dir}_f0` under `godot/assets/jada/pass2/`.

A separate LIVE SE/SW pull request is **UNVERIFIED**. The repo has no open pull request. Branch `art/jada-live-walk-se-v4` (`ecf8440`, 2026-12-02) adds eight files, `jada_live_walk_se_01.png` … `_08.png`, and does not wire them into `player.gd`. That branch has no SW LIVE frames.

## Diner shell

Visible walls are the approved ring TileSet cells in `godot/assets/tiles/diner/ring/`, instanced from `godot/scenes/walls/*.tscn` and stamped by `_place_wall_tilemap` (`diner_level.gd`). Scale 1, nearest, no flip. PR **#30** (merged 2026-10-13) replaced the wall shell with those cells. The header on `diner_level.gd` (lines 4–8 and 38–40) says volume paint is parked and the ring tiles must not be sealed or stretched. `_place_wall_fill` only deletes `WallFill`.

The interior floor is a `TileMapLayer` filled in code (`_try_fill_floor_layer`), checker from `floor_a` / `floor_b`. Those PNGs are the output of `tools/build_diner_iso_tiles.py` (see `docs/ASSET_PROVENANCE.md`). Sidewalk, curb, street, and the yellow dashes are `Polygon2D` quads from `_place_exterior_rings`, not those exterior PNGs. The exterior TileMap cells are cleared to a transparent image in `_ensure_exterior_tiles`. The bar run also gets a painted quad slab (`_place_bar_slab`).

`godot/scenes/levels/diner.tscn` holds the backdrop polygon, an empty floor layer, the player, the camera, and the HUD. The room layout is built in `diner_level.gd` when the scene runs.

## Also on main since the September status

- PR **#35** waits for the win sting before the ending bed (`aaf57b8`).
- PR **#33** aligned Episode 1 docs with the locked diner card.
- PR **#32** put the south door and lanterns on ring cells (`se_door`, `se_lantern`).
- PR **#31** draws the cream front wall over the back-wall green at the west tip.
- PR **#27** locked the interaction card into the play loop.
- Audio files actually in git: nine `godot/assets/sfx/sfx_*.wav` and two music files, `bgm_title.wav` and `bgm_venue_01_diner.wav`. `GameAudio` still names venue beds 2–10 plus rival, final-boss, and ending stems. Those wavs are not in the tree.

Pixel-level sources for every image under `godot/assets/` are in `docs/ASSET_PROVENANCE.md`. A cleanup list for the owner, not done here, is in `docs/CLEANUP_PROPOSAL.md`.
