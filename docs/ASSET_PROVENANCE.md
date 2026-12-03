# Asset provenance (read-only)

Survey of every image under `godot/assets/` on `main` at `96fc19b` (2026-12-03). Nothing in this report was deleted or rewritten. Pixel compares ran in memory and under `/tmp`. Generators were not pointed at the repo.

307 paths end in `.png`. 305 decode as PNG. The two `godot/assets/ref/` files are JPEG data with a `.png` name (same bytes as `ArtSource/callouts/`).

## How a match was decided

- **Generator.** RGBA pixels equal the image built by calling the paint functions in `tools/build_diner_iso_tiles.py`, `tools/make_temp_floor_tiles.py`, `tools/make_ep1_staff.py`, or `tools/make_diner_staff.py`. `main()` was not run, so the repo was not rewritten.
- **Slicer.** RGBA pixels equal a fresh run of `tools/slice_jada_pass2.py`, `tools/slice_diner_furniture.py`, or `tools/slice_diner_furniture_broken.py` with output forced under `/tmp`, reading the ArtSource PNGs.
- **Sheet.** The PNG is an exact sub-rectangle of a real PNG under `ArtSource/tilesets/`, `ArtSource/Jada/`, `ArtSource/npc/`, or `ArtSource/actions/`. Delivery screenshots were not searched.
- **No pixel match.** None of the above. Commit messages are then the evidence, and the parent is **UNVERIFIED** where the commit does not name a sheet.

Several files named `.png` under `ArtSource/` are JFIF 1280×720 (8-dir Jada, waiter, manager, smash, exterior sidewalk/street, envelope kit). A JPEG cannot be a lossless parent of a PNG slice. Those were not used as sheet matches.

No file in the repo states a CC0 or other license. Under the studio rules in `ArtSource/ART_PIPELINE.md`, a third-party sheet is unfinished until that note exists, and a hand-drawn Aseprite source is unfinished until the owner confirms it.

## Runtime pixels and geometry

These draw pixels or fills while the diner runs. Line numbers are `godot/scripts/diner_level.gd` unless another file is named.

| Call | Lines | What it does on `main` |
|------|-------|------------------------|
| `_make_diamond_floor` | 848–865, `set_pixel` at 864 | Builds a 64×32 checker diamond. `_restaurant_floor` (490–494) uses it when `floor_a` / `floor_b` fail `_looks_like_diner_checker`. The committed PNGs pass that test, so this is the fallback, and it is still in the play path. |
| `_seal_wall_texture` | 556–582, `set_pixel` at 578 | Recolors near-black wall pixels. `_tex` (356–357) runs it for every `WALL_IDS` load (`wall_se`, `wall_sw`, corners, `door_se`, `window_se`). Visible ring cells do not go through `_tex`. Hidden QC probes do (`_place_qc_wall_probe`). |
| `_fit_ext_diamond` | 784–832, `Image.create` 821, `set_pixel` 831 | Crops, resizes, and diamond-masks an exterior texture. **No caller** found. |
| `_make_flat_ground` | 834–839 | Solid 64×32 fill. **No caller** found. |
| `_make_transparent_tile` | 842–845 | Clear 64×32 image. `_ensure_exterior_tiles` (769–781) stores it over the exterior tile ids, so the TileMap's sidewalk and street cells draw nothing. |
| `_fit_broken_texture` | 405–424 | `Image.resize` on broken props that exceed a max width. Called from `_tex`. |
| `_build_polygon_floor` | 642–664 | One `IsoHelper.make_floor_tile` / `make_diamond` polygon per cell. Runs only if the floor layer is missing or the tileset fails (`_build_diner` 321–325). `diner.tscn` has a Floor layer, so the TileMap path is the one that runs. |
| `_place_exterior_rings` | 990–1022 | **Live.** Light sidewalk quad, street apron, curb band. |
| `_add_street_apron` | 1049–1059 | **Live.** Dark street quad plus a darker lip. |
| `_add_ring_band` | 1062–1065 | **Live.** Quad band between two diamonds. |
| `_add_street_dashes` / `_dash_span` | 1068–1092 | **Live.** Yellow dash quads on the far street. |
| `_add_quad` | 1482–1496 | Builds each of those `Polygon2D`s. |
| `_disable_city_plate` | 869–887 | Recolors the scene `Backdrop` `Polygon2D` (`diner.tscn` lines 10–14) to `STREET_COLOR` and hides the city plate. Called from `_ready` (222). |
| `_place_bar_slab` | 1922–1955 | **Live**, from `_place_stage` (1579). White-top / green-base quads under the counter so the bar reads as one run. |
| `_place_wall_fill` | 1120–1122 | **Parked.** Calls `_clear_wall_fill` (1096–1103), which deletes `WallFill`. |
| `_hull_elevation`, `_add_sealed_face`, `_add_corner_pillar`, `_add_kitchen_back_wall`, `_iso_wall_face`, `_add_hull_door` | 1423–1479 | Volume-paint helpers. **No caller** from the play path. They still build cream/green/roof quads if something calls them. |
| `_stamp_env` | 1546–1567 | Can `flip_h` and crop an envelope sprite. **No caller** found. `_place_envelope_south`, `_place_envelope_corners`, and `_place_envelope_sides` are empty. |
| `IsoHelper.make_diamond` / `make_floor_tile` | `iso_helper.gd` 58–89 | Polygon diamonds. Used by the floor fallback. |
| `IsoHelper.diamond_points` | `iso_helper.gd` 74–82 | Collision hulls, not a picture. `player.gd` 134–136, `npc.gd` 44, `diner_level.gd` 1705. |
| `IsoFrames.synthesize_walk` / `_shift_image` | `iso_frames.gd` 303–314, 631–639 | Shifts one frame up and down to fake a walk when a facing has fewer than two unique frames. LIVE SE/SW and cardinal walks go through `make_walk_cycle` (286–300). |
| `IsoFrames.strip_guides` | `iso_frames.gd` 317–374, `set_pixel` 370 | Punches grey guide pixels in the foot box to alpha 0. |
| `IsoFrames._harden_actor_bytes` | `iso_frames.gd` 460–487 | Rewrites actor alpha and strokes the silhouette. Pass 2 and NPC loads use it. Locked Jada PNGs use `_load_locked_png` and skip it. |
| `IsoFrames.fit_to_jada_height` | `iso_frames.gd` 590–604 | Nearest resize to 64px height when a frame is taller than 72. The 8-dir NPC frames are ~230px tall, so this runs when they load. |

## `godot/assets/jada/normal/` — locked diagonals (27)

No generator match. No slicer match. No exact rectangle inside the PNG ArtSource sheets. Source is the locked-art commits. JPEG parents were not compared.

| Files | Size | Opaque colors | Evidence |
|-------|------|---------------|----------|
| `jada_normal_walk_nw_01.png` … `_08.png` (8) | 64×64 | 16 each | PR **#38**, commit `ab5985d` ("Play the locked frames on Jada's NW normal walk.") |
| `jada_normal_walk_ne_01.png` … `_08.png` (8) | 64×64 | 16 each | PR **#39**, commit `de46677` |
| `jada_normal_walk_se_01.png` … `_08.png` (8) | 64×64 | 99–236 | PR **#42**, commit `66a82dd` ("approved 8-frame Jada SE walk art … unedited"). Wired in `9cca733`. |
| `jada_normal_idle_se.png` | 48×64 | 19 | PR **#41**, commit `50d2ac4` ("locked Jada idle art SE/NE/NW"). Wired in `24ef48d`. |
| `jada_normal_idle_ne.png` | 48×64 | 16 | same |
| `jada_normal_idle_nw.png` | 48×64 | 17 | same |

There is no `jada_normal_idle_sw` and no `jada_normal_walk_sw_*`. The script flips SE.

Risk: none of these matched a script. They are the owner's locked frames as far as the commits say. Aseprite source file in-repo: **UNVERIFIED**. No license line, which is fine if they are the studio's own drawings and unfinished if they are not.

## `godot/assets/jada/live/` (8)

`jada_live_walk_ne_01.png` … `_08.png`, each 64×64, 20 opaque colors. No pixel match to a generator, slicer, or PNG sheet.

Evidence: PR **#40**, commit `53a589e` ("locked phone-up frames"). `player.gd` plays them only for LIVE + moving + NE.

No LIVE SE or LIVE SW file is on `main`. Branch `art/jada-live-walk-se-v4` (`ecf8440`) adds eight SE files and is not merged. Whether those eight match a sheet was not compared (they are not on `main`).

## `godot/assets/jada/` root (27)

**Pass 2 slices, duplicated from `pass2/`.** Exact match of `slice_jada_pass2.py` against `ArtSource/Jada/jada-pass2-4dir.png` and `jada-walk-ne-nw.png` (both real PNGs, 1536×1024):

`idle_ne.png`, `idle_nw.png`, `idle_se.png`, `idle_sw.png`, `walk_ne_0.png`, `walk_ne_1.png`, `walk_ne_2.png`, `walk_ne_3.png`, `walk_nw_0.png`, `walk_nw_1.png`, `walk_nw_2.png`, `walk_nw_3.png`, `walk_se_0.png`, `walk_se_1.png`.

All 48×64. The same bytes are under `godot/assets/jada/pass2/` (see below).

**Portraits, no pixel match.** Commit `91b0eaa` (2026-08-08, "checkpoint before checking out main"). Thousands of colors. Not used as the in-world walk (`godot/assets/jada/TEMP.md`). Parent sheet: **UNVERIFIED**.

`Jada.png` (135×342; same pixels as `Jada_idle_handsHips.png`), `Jada_angry_steam.png`, `Jada_crop_alt.png`, `Jada_crop_angry_live.png`, `Jada_crop_idle.png`, `Jada_dress_alt.png`, `Jada_dress_angry.png`, `Jada_dress_idle.png`, `Jada_idle_alt.png`, `Jada_idle_armsCrossed.png`, `Jada_idle_handsHips.png`, `Jada_point.png`, `Jada_point_alt.png`.

Risk: large unique-color portraits with no recorded license and no Aseprite file named in the commit.

## `godot/assets/jada/pass2/` (48)

**Slicer matches** (48×64), same tool as the root copies. Alias filenames that share one image:

| On disk | Slicer cell |
|---------|-------------|
| `idle_se.png` `idle_ne.png` `idle_sw.png` `idle_nw.png` | same names |
| `walk_ne_0.png` `walk_ne_00.png` | `walk_ne_0` |
| `walk_ne_1.png` `walk_ne_01.png` | `walk_ne_1` |
| `walk_ne_2.png` `walk_ne_02.png` | `walk_ne_2` |
| `walk_ne_3.png` `walk_ne_03.png` | `walk_ne_3` |
| `walk_nw_0.png` `walk_nw_00.png` | `walk_nw_0` |
| `walk_nw_1.png` `walk_nw_01.png` | `walk_nw_1` |
| `walk_nw_2.png` `walk_nw_02.png` | `walk_nw_2` |
| `walk_nw_3.png` `walk_nw_03.png` | `walk_nw_3` |
| `walk_se_0.png` `walk_se_00.png` | `walk_se_0` |
| `walk_se_1.png` `walk_se_01.png` | `walk_se_1` |
| `walk_sw_0.png` `walk_sw_00.png` `walk_sw_01.png` | **`walk_se_0` again** |

The three `walk_sw_*` names are not a flip. They are the SE frame 0 pixels. The slicer itself deletes `walk_sw_*` when it runs. Something copied SE frame 0 back onto those names afterward. Risk: a filename that claims a SW cycle and holds an SE frame.

**15-color 8-dir and smash, no pixel match** (commit `2456b32`, "Art Director bounce re-drop"):

Idles: `jada_idle_n.png` (75×190), `jada_idle_ne.png` (90×216), `jada_idle_e.png` (95×224), `jada_idle_se.png` (94×198), `jada_idle_s.png` (75×198), `jada_idle_sw.png` (94×220), `jada_idle_w.png` (93×198), `jada_idle_nw.png` (84×190).

Walks, one frame each: `jada_walk_n_f0.png`, `jada_walk_ne_f0.png`, `jada_walk_e_f0.png`, `jada_walk_se_f0.png`, `jada_walk_s_f0.png`, `jada_walk_sw_f0.png`, `jada_walk_w_f0.png`, `jada_walk_nw_f0.png`.

Smash copies: `jada_smash_se_00.png` … `_04.png` (same bytes as `godot/assets/jada/actions/`).

`ArtSource/Jada/jada-8dir-idle-walk.png` and `ArtSource/actions/jada-smash-kick-se.png` are JPEG 1280×720. Lossless cut: **UNVERIFIED**. `make_ep1_staff.py` does not match (wrong size, different palette).

These are what cardinal idles and the LIVE SE/SW fallback still load. `fit_to_jada_height` resizes them at runtime because they are taller than 72px. That resize is a studio-rule problem (stretched at load) even though the file itself is a drop, not a fill.

## `godot/assets/jada/actions/` (5)

`jada_smash_se_00.png` (215×274), `_01.png` (252×267), `_02.png` (252×267), `_03.png` (252×272), `_04.png` (207×275). 15 opaque colors. Same bytes as `pass2/`. Same commit `2456b32`. Same JPEG limitation. Duplicated under `pass2/`.

## `godot/assets/npc/` (32)

Waiter and manager, eight directions, idle and `walk_*_f0`. Sizes run from 94×239 to 129×239. 14–15 opaque colors (skin and cloth tones, not the flat green/purple of the ellipse script).

**Not** `tools/make_ep1_staff.py`. That script's header says it writes 48×64 `waiter_*` and `manager_*` into this folder ("No ArtSource NPC sheet exists"). Regenerating `waiter()` / `manager()` produces 48×64 images that match none of these 32 files.

Evidence for the files that are here: commit `2456b32` (the 8-dir re-drop) and earlier `fff4791` ("Pass2 waiter and manager"). `ArtSource/npc/waiter-8dir-idle-walk.png` and `manager-8dir-idle-walk.png` are JPEG 1280×720. Lossless parent: **UNVERIFIED**.

Risk: the generator script is still in `tools/` and describes itself as the shippable cast, which is now false. The frames that do ship are a posterized drop with no lossless sheet. Runtime `fit_to_jada_height` scales them.

Full list: `manager_idle_{n,ne,e,se,s,sw,w,nw}.png`, `manager_walk_{n,ne,e,se,s,sw,w,nw}_f0.png`, `waiter_idle_{n,ne,e,se,s,sw,w,nw}.png`, `waiter_walk_{n,ne,e,se,s,sw,w,nw}_f0.png`.

## `godot/assets/npcs/` (3)

Pixel-exact `tools/make_diner_staff.py` (header: "Tiny 8-bit iso staff sprites"):

| File | Match | Colors |
|------|--------|--------|
| `rival.png` | `paint_rival()` 48×64 | 9 |
| `security.png` | `paint_security()` 48×64 | 9 |
| `thief.png` | `paint_thief()` 48×64 | 7 |

Risk: script-drawn pixels. The Episode 1 card does not spawn these roles. The files are still in the tree. `waiter.png` and `manager.png` are gone from this folder (they remain inside `outrage-diner-pr4-godot.tgz`).

## `godot/assets/props/` (32) and the furniture copies in `tiles/diner/`

Every prop PNG matches a slicer cell from a real PNG sheet.

Intact, `slice_diner_furniture.py` ← `ArtSource/tilesets/diner-iso-furniture.png`:

`booth_double_se.png` (80×72), `booth_single_se.png` (55×63), `table_condiments.png` (55×66), `table_empty.png` (53×55), `chair_se.png` (44×60), `stool.png` (39×47), `counter_l_se.png` (111×72), `counter_se.png` (53×55), `register.png` (52×65), `hatch_se.png` (58×74), `trash.png` (44×59), `glass.png` (32×41), `plate.png` (51×35), `cup.png` (34×55), `menu_sign.png` (56×62), `plant.png` (40×57).

Broken, `slice_diner_furniture_broken.py` ← `diner-iso-furniture-broken.png`:

`booth_double_broken.png` (78×74), `booth_single_broken.png` (44×57), `table_toppled.png` (57×58), `table_cracked.png` (53×58), `chair_fallen.png` (47×48), `stool_snapped.png` (44×35), `counter_l_broken.png` (105×70), `counter_broken.png` (47×52), `register_broken.png` (53×69), `hatch_broken.png` (56×74), `block_broken.png` (50×43), `glass_shatter.png` (45×41), `plate_spill.png` (52×45), `cup_spill.png` (52×43), `menu_flat.png` (74×45), `plant_dumped.png` (68×46).

Each of those 32 also exists, same bytes, under `godot/assets/tiles/diner/`.

Alias copies in `tiles/diner/` only (same pixels, second name): `booth_double_torn.png` = `booth_double_broken`, `booth_single_torn.png` = `booth_single_broken`, `register_open.png` = `register_broken`, `stool_tipped.png` = `stool_snapped`, `vent_block.png` = `block_broken`.

Risk: the slices match the sheets, and the sheets have no license note. Whether they are Aseprite originals is **UNVERIFIED**. They are not the ellipse painters.

## `godot/assets/tiles/` (13)

| File | Size | Colors | Evidence |
|------|------|--------|----------|
| `floor_a.png` | 64×32 | 4 | Exact `build_diner_iso_tiles.paint_floor("orange")`. Same bytes as `tiles/diner/floor_a.png`. |
| `floor_b.png` | 64×32 | 4 | Exact `paint_floor("cream")`. Same bytes as `tiles/diner/floor_b.png`. |
| `floor_dirty.png` | 64×32 | 6 | Exact `paint_floor("spill")`. Dup in `tiles/diner/`. |
| `floor_mat.png` | 64×32 | 6 | Exact `paint_floor("rug")`. Dup in `tiles/diner/`. |
| `floor_sidewalk.png` | 64×32 | 5 | Exact `paint_floor("sidewalk")`. Dup in `tiles/diner/`. |
| `temp_floor_a.png` | 64×32 | 2 | Exact `make_temp_floor_tiles.py` `FLOOR_A`. Header: "TEMP 64x32 iso floor diamonds … Not final art." |
| `temp_floor_b.png` | 64×32 | 2 | Exact `FLOOR_B` from that script. |
| `wall_se.png` `wall_sw.png` `wall_corner_in.png` `wall_corner_out.png` `door_se.png` | 64×80 | 7 | Not equal to today's `paint_wall`. `wall_se` differs in 663 of 5120 pixels. |
| `window_se.png` | 64×80 | 7 | Same bytes as `tiles/diner/window_se.png`. Not equal to `paint_wall("window_se")`. |

`ArtSource/tilesets/diner-iso-walls-floors.png` is 440×136 and is pixel-identical to the sheet that `build_diner_iso_tiles.py` composes from `paint_floor` and `paint_wall`. The "source sheet" is the script's output.

The suspect "`floor_a` / `floor_b` come from `make_temp_floor_tiles.py`" is the temp pair, not these. `floor_a.png` and `floor_b.png` match the other painter. Both are script-drawn. Risk: painted fills used as the interior checker (`_restaurant_floor` prefers these PNGs). The temp pair is a second, unused-by-name, solid diamond.

The 64×80 wall modules are the same size as the painter and use 6–7 colors. They are not an exact export of the function as it stands. Treat them as the same painted family with a later edit. The edit itself is **UNVERIFIED**. They are not the visible hull. The ring is.

## `godot/assets/tiles/diner/` walls and the five extra props

Floors: the five `floor_*.png` above (duplicates of `tiles/`).

Wall modules, 64×80, 6–7 colors, no exact `paint_wall` match. `diner/wall_se.png` differs from today's `paint_wall("se")` in 3435 of 5120 pixels, so it is not the same bitmap as `tiles/wall_se.png`.

Names: `door_se.png`, `wall_door.png`, `wall_door_se.png` (those three share one image), `window_se.png`, `wall_window.png`, `wall_window_se.png` (`window_se` matches `tiles/window_se.png`; `wall_window` matches `wall_window_se`), `wall_se.png`, `wall_sw.png`, `wall_corner_in.png`, `wall_corner_inner.png`, `wall_corner_north.png` (those three share one image), `wall_corner_out.png`, `wall_corner_outer.png`, `wall_corner_south.png` (those three share one image), `wall_corner_east.png`, `wall_corner_west.png`.

15-color extras, no slicer match, commit `2456b32`: `diner_chair_tipped.png` (138×128), `diner_prop_cup_spilled.png` (78×54), `diner_prop_glass_shards.png` (62×62), `diner_prop_plant_toppled.png` (117×79), `diner_prop_plate_spill.png` (149×92). Same posterized family as the 8-dir drop. Parent: **UNVERIFIED**.

Furniture names in this folder are the prop duplicates and aliases listed above.

## `godot/assets/tiles/diner/ring/` (12) — the visible walls

No generator match. No slicer match. No exact rectangle in the PNG sheets. Flat palettes (3–9 opaque colors). `se_solid.png` is three colors: cream `(245,236,210)`, shade `(210,188,150)`, ink `(18,18,16)`.

| File | Size | Colors | Commit |
|------|------|--------|--------|
| `ne_solid.png` `nw_solid.png` `se_solid.png` `sw_solid.png` | 33×85 | 4–6 | `633ded9` PR **#30** ("approved ring tiles") |
| `ne_window.png` `nw_window.png` | 33×85 | 9 | same |
| `corner_north.png` `corner_south.png` | 65×85 | 8 and 5 | same |
| `corner_east.png` `corner_west.png` | 33×101 | 4 and 5 | same |
| `se_door.png` | 33×85 | 7 | `25e025b` PR **#32** |
| `se_lantern.png` | 33×85 | 6 | `25e025b` PR **#32** |

The commit says the panels are approved and must not be flipped or recolored. It does not name an Aseprite file or a license. A hand-drawn source in the repo: **UNVERIFIED**. Risk: they are the walls the player sees, and they are flat fills at tile size. That is the studio rule against painted fills if no approved cut is produced. This report does not remove them.

## `godot/assets/tiles/exterior/` (15)

`ext_city_backdrop_plate.png` (1280×720) is pixel-identical to `ArtSource/tilesets/diner-city-backdrop-plate.png`, which is a real PNG. Commit `1b4046e`. `_disable_city_plate` hides it.

The other 14 are unique, hundreds to thousands of colors, no exact sub-rectangle of the PNG sheets. `ArtSource/tilesets/diner-iso-exterior-sidewalk-street.png` is a JPEG 1280×720, so a lossless cut is **UNVERIFIED**. Commit `1b4046e`, with a later touch in `2f12de5`. `_ensure_exterior_tiles` throws the sidewalk and street textures away and draws polygons instead. `ep1-exterior.tgz` holds the same slice names; 15 of its files byte-match the tree and 2 differ (not opened further).

Files: `ext_curb_seg.png` (204×219), `ext_extra_13.png` (223×203), `ext_sidewalk.png` (233×219), `ext_sidewalk_b.png` (244×159), `ext_sidewalk_corner.png` (237×219), `ext_sidewalk_crack.png` (234×219), `ext_sidewalk_curb.png` (233×219), `ext_sidewalk_manhole.png` (233×219), `ext_street.png` (233×190), `ext_street_gutter.png` (236×191), `ext_street_round_curb.png` (234×189), `ext_street_white.png` (234×192), `ext_street_yellow.png` (235×219), `ext_transition.png` (71×127).

Risk: high-color slices that never appear, plus a polygon street that does. The slices may be the 3D slabs the script comments refuse to stamp (`_place_exterior_slices` is an empty `pass`).

## `godot/assets/tiles/envelope/` (20)

Commit `1431bd1` ("iso envelope kit"). No pixel match to a PNG sheet. `ArtSource/tilesets/diner-iso-envelope-kit.png` is a JPEG 1280×720. Lossless parent: **UNVERIFIED**. `_place_envelope_*` does not stamp them. mac28 comments say the corner stamps were removed from the live scene.

`env_sheet_master.png` is 1280×720 (9599 colors in a stride sample). The rest are roughly 60–210px on a side and 1700–7600 colors: `env_corner_a.png`, `env_corner_b.png`, `env_door_a.png`, `env_door_b.png`, `env_extra3.png`, `env_extra4.png`, `env_hvac.png`, `env_lantern_l.png`, `env_lantern_r.png`, `env_roof_gravel.png`, `env_roof_smooth.png`, `env_slab_a.png`, `env_slab_b.png`, `env_stairs_a.png`, `env_stairs_b.png`, `env_trim_a.png`, `env_trim_b.png`, `env_wall_panel.png`, `env_wall_window.png`.

## `godot/assets/ref/` (2)

`EP1_BAR_ALIGNMENT_CALLOUT.png` and `EP1_STREET_HULL_CALLOUT.png`. JPEG, byte-identical to `ArtSource/callouts/`. Commit `417e840`. Reference plates, not tiles. They fail a PNG decode on purpose of the extension.

## Top risks

1. **Polygon street.** The picture outside the walls is `_place_exterior_rings` / `_add_street_apron` / `_add_street_dashes` (quads and a yellow dash), while the exterior PNGs are replaced with a clear tile.
2. **Script-painted floors.** `floor_a`, `floor_b`, `floor_dirty`, `floor_mat`, and `floor_sidewalk` are `paint_floor`. The ArtSource walls-floors sheet is that same script. `temp_floor_a` / `temp_floor_b` are a second painter marked "Not final art."
3. **Runtime painters still in the play file.** `_make_diamond_floor`, `_seal_wall_texture`, `_fit_broken_texture`, and the live `_place_bar_slab` volume.
4. **Parked volume code is still in `diner_level.gd`.** `_place_wall_fill` is a no-op delete. `_hull_elevation` and `_add_sealed_face` still know how to draw the cream+green hull.
5. **Ring cells are flat fills** (3–9 colors) with no lossless parent in git. They are the walls on screen. The commit calls them approved. A hand-drawn master is **UNVERIFIED**.
6. **`npcs/rival.png`, `security.png`, `thief.png`** are `make_diner_staff.py`.
7. **`make_ep1_staff.py` does not match `assets/npc/`**, and its header still says it writes the shippable cast.
8. **8-dir Jada, NPC, smash, and `diner_prop_*`** are ~15-color drops whose named ArtSource parents are JPEG. Cardinal idles and LIVE SE/SW still display the Jada set, after a runtime resize.
9. **No license note** on the furniture sheets or the portrait PNGs.
10. **Pass 2 `walk_sw_*` is a copy of SE frame 0**, and the room layout is built in script rather than placed in `diner.tscn`.
