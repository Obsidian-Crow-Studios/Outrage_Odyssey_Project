# Cleanup proposal (do not do this yet)

For the owner to approve later. This file is a proposal. It does not move, delete, or edit any code, art, audio, scene, or tool.

`main` at `96fc19b`. Evidence is in `docs/ASSET_PROVENANCE.md`.

Effort below is scope (which files, how invasive). It is not a calendar estimate.

## 1. Hand-place the diner in `diner.tscn` plus a TileSet `.tres`

**Now:** `godot/scenes/levels/diner.tscn` is a backdrop polygon, an empty `Floor` TileMapLayer, the player, the camera, and the HUD. `_build_diner` in `godot/scripts/diner_level.gd` fills the floor, stamps the ring, places props, and spawns the cast every time the scene runs. The wall TileSet is built in `_make_wall_tileset` from `godot/scenes/walls/*.tscn`. There is no `.tres` TileSet in the repo.

**Proposed:** One isometric TileSet resource, and the floor, ring, and props placed by hand in `diner.tscn` (or a child scene). `diner_level.gd` would keep the interaction card, heat, smash swaps, and the cast. It would stop writing the room.

**Risk:** High. QC (`qc_capture.gd`) and the layout checks read cell coordinates, ring joins, booth counts, and the continuous bar from the scripted stamp. A hand-placed map that drifts by one cell fails those checks and the plate. The ring's no-flip join (`_wall_join_failures`) has to stay true in the editor, not only in the script.

**Effort:** The layout half of `diner_level.gd` (floor fill, wall modules, prop placement) plus a new TileSet resource and the scene. Gameplay script stays. Needs an in-engine Godot 4.7 screenshot and the owner's OK before it could merge, per the art rules.

## 2. Remove the parked painter code

**Now:** `_place_wall_fill` only deletes `WallFill`. These have no caller and still know how to paint: `_hull_elevation`, `_add_sealed_face`, `_add_corner_pillar`, `_add_kitchen_back_wall`, `_iso_wall_face`, `_add_hull_door`, `_fit_ext_diamond`, `_make_flat_ground`, `_stamp_env`. The Oct 1 no-volume rule is a comment plus that delete.

**Leave in place until a separate approval:** the live drawers. `_place_exterior_rings`, `_place_bar_slab`, `_make_diamond_floor`, `_seal_wall_texture`, and `_make_transparent_tile` still run. Deleting those in the same change would change the picture.

**Risk:** Medium. A string-called method or a QC probe might still name a "dead" function. A search of `*.gd` found no callers for the list above. Confirm again at the time of the change.

**Effort:** Delete the unused functions in `diner_level.gd` only. No art files. Small diff, easy to review, still needs a screenshot so the diner looks the same after the delete.

## 3. Replace the polygon street with real tiles

**Now:** `_place_exterior_rings`, `_add_street_apron`, and `_add_street_dashes` draw the sidewalk, curb, asphalt, and yellow dashes as `Polygon2D` color fills. `_ensure_exterior_tiles` replaces the exterior TileMap textures with a clear 64×32 image. The PNGs in `godot/assets/tiles/exterior/` are not what the player sees. Comments in `_place_exterior_slices` say those sheets are 3D slabs and must not be stamped or the floor turns into stairs.

**Proposed:** Flat isometric sidewalk and street cells, cut from approved art, placed on the floor TileMap. Then delete the quad street.

**Risk:** High. The plate requires a light sidewalk belt and a darker street ring, and it fails a floating hull. The current polygons are what satisfy that read. Dropping them in for the existing exterior PNGs can bring back the staircase the comments describe. New cells need a license note or an Aseprite source.

**Effort:** New tile art plus the exterior branch of `_try_fill_floor_layer` and `_place_exterior_rings`. Do not start until the cells exist. Screenshot against the layout plate.

## 4. Remove `tools/make_*.py`

**Now, four scripts:**

| Script | What a pixel compare showed |
|--------|------------------------------|
| `tools/make_temp_floor_tiles.py` | Exact match for `temp_floor_a.png` and `temp_floor_b.png`. Header says "Not final art." |
| `tools/build_diner_iso_tiles.py` is **not** a `make_*.py`. It is the painter for `floor_*.png` and for `ArtSource/tilesets/diner-iso-walls-floors.png`. Listed here so it is not forgotten. Removing only `make_*.py` leaves this one. |
| `tools/make_ep1_staff.py` | Does **not** match `godot/assets/npc/`. Header still says it writes the shippable waiter and manager. |
| `tools/make_diner_staff.py` | Exact match for `godot/assets/npcs/rival.png`, `security.png`, `thief.png`. |
| `tools/make_loop_chirps.py` | Writes placeholder wavs. This pass did not compare wav bytes. The nine SFX and two BGM files are the ones `GameAudio` can play. |

Nothing outside `tools/` calls these by name.

**Proposed:** Delete the four `make_*.py` files, and decide separately about `build_diner_iso_tiles.py`. Deleting a script does not delete the PNGs it already wrote. Those PNGs stay until the owner replaces them with TileSet cells.

**Risk:** Low for the scripts, medium if someone still regenerates floors from `build_diner_iso_tiles.py` and overwrites the sheet. `make_loop_chirps.py` could overwrite the diner masters if it were run. Confirm no local workflow still shells out to them.

**Effort:** Delete four files. No scene change. The painted PNGs remain until item 1 or 3 replaces them.

## 5. Root `.tgz` blobs

Three archives at the repo root:

| Archive | About | Spot-check against the tree |
|---------|--------|------------------------------|
| `ep1-8dir-smash.tgz` (~1.3 MB) | `slices/jada8/` and `slices/npc8/` from the 2026-09-08 drop | Jada slice names that were compared byte-match `godot/assets/jada/pass2/` and `actions/`. NPC names live in the archive as `slices/npc8/` and on disk as `godot/assets/npc/`. |
| `ep1-exterior.tgz` (~1.4 MB) | Exterior slices plus two ArtSource masters | 15 members byte-match the tree. 2 differ. This pass did not open the two that differ. |
| `outrage-diner-pr4-godot.tgz` (~1.2 MB) | Older Godot tree snapshot (commit `4be3fc6`, "Desktop drop archive") | 314 members byte-match, 32 differ, and it still contains `godot/assets/npcs/waiter.png` and `manager.png`, which are not in the working tree. |

**Proposed:** Delete the three archives after the owner agrees the extracted files are the copies that matter.

**Risk:** Medium. `outrage-diner-pr4-godot.tgz` is the remaining copy of the removed waiter and manager blobs and of 32 files that are not byte-identical to `main`. Deleting it drops that snapshot. The 8-dir and exterior archives are mostly duplicates, with two exterior members unchecked.

**Effort:** Three deletions once the differing members are listed for the owner. No game change.

## Order, if the owner says yes

1. Items 4 and 5 can land as their own docs-free cleanup PRs. They do not change the running diner, except that a later accidental run of a deleted script becomes impossible.
2. Item 2 after a screenshot that the parked delete did not change the frame.
3. Item 3 only with new approved tiles.
4. Item 1 last, because it moves the layout the other items sit on.

Each of those would be its own pull request, with a Godot 4.7 screenshot, and would wait for an explicit OK. This proposal is not that OK.
