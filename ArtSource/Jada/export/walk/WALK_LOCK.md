# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame. The planted shoe sits near x=24 (the cell centre). On the NE stride frames the torso and the forward foot reach up-right of that shoe, so the opaque centroid is not a fixed x.
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Two wardrobes. Default locomotion is the no-phone set. Going Live and Outburst use the phone-up set for SE, SW, NE, and NW.
- LIVE SE/SW stays the soft-passed plant cycle. Do not recut those plants.
  - `assets/jada/walk/se_0.png` is the right-foot plant and `se_1.png` is the left-foot plant. Both are byte-identical to head `552e452` (`se_0` sha256 `02a8aad7a220fa08943655b45aa3dfc2b7214708e7218624d355520f2fbeb5a3`, `se_1` sha256 `90ed0170f78be660af6dbe5e78d7684b9db560c8e104c25fe6202b98988d0660`).
  - `se_2.png` is the feet-together rest (sha256 `e6aefcfe15f986f67687c254c679478f8923a13b2b4ae6efd38d0d760d2c5133`). Source: `jada-iso-pass1.png` column 0 (SE), row 0 idle. Nearest factor 3, shoes on y=61 near x=24. Pass1 SE walk rows 3 and 4 turn toward profile and are not used.
  - `se_2.png` stays on disk as the feet-together cell. It has the phone down, so `walk_se_live` does not play it. Viral movement is the two phone plants only: `se_0`, `se_0`, `se_1`, `se_1` at 8 fps. SW is that cycle with `flip_h`. There is no phone-up feet-together rest to put between them.
- Normal SE/SW has no phone in either frame. Source: `jada-pass2-4dir.png`. Top column 0 is the feet-together rest (`normal/se_1.png`). Bottom column 0 is the right-foot plant (`normal/se_0.png`). Bottom column 1 is the same right-foot stride (silhouette IoU about 0.96), not a left foot. The 8-dir SE walk is that same right-foot stride. There is no no-phone left-foot SE drawing on these sheets, so it was not invented. `walk_se` still plays plant, rest, plant, rest, and both plant beats are that one right-foot cell. Nearest factor 6. SW is `flip_h` of that cycle.
- NE and NW prior PASS (the four-frame `jada-walk-ne-nw.png` playback) is lifted. Those root `ne_*.png` / `nw_*.png` cells are retired.
- LIVE NE and LIVE NW are own cuts from `jada-iso-pass1.png`, nearest factor 3, phone up. Columns are SE, SW, NW, NE. On the back-view columns, walk rows 0 and 1 turn toward the camera (NW row 0 matches the SE front plant, IoU about 0.94) and are not used. Walk rows 2 and 3 keep the back-view head and are opposite feet (leg IoU about 0.52).
  - `live/ne_0.png` plant A = NE column walk row 2. `live/ne_1.png` plant B = walk row 3. `live/ne_2.png` is the arms-down idle and is not a LIVE movement frame. `walk_ne_live` plays plant A, plant A, plant B, plant B.
  - `live/nw_0.png` and `live/nw_1.png` are the NW column's walk rows 2 and 3. `live/nw_2.png` is the arms-down idle and is not played while moving. Not a mirror of NE. `walk_nw_live` holds each phone plant twice, same as SE.
- Normal NE and NW are no-phone. The stride is frame 0 of `jada-walk-ne-nw.png` (top row NE, bottom row NW, each its own cut). Frames 0 and 2 of each row are the same foot (NE leg IoU about 0.83). Frames 1 and 3 are a passing pose of that same foot, not the opposite plant. The feet-together rest is the matching idle on `jada-pass2-4dir.png` (NE top column 1, NW top column 3). Nearest factor 6.
  - `normal/ne_0.png` stride, `normal/ne_1.png` rest. `walk_ne` plays stride, rest, stride, rest.
  - `normal/nw_0.png` stride, `normal/nw_1.png` rest. `walk_nw` plays the same timing. Not an NE flip.
- Standing uses the same split. Normal idle is the Pass 2 arms-down set (`jada_idle_*.png`).
- Pass1 row 0 (the feet-together rests `se_2.png`, `walk/live/ne_2.png`, `walk/live/nw_2.png`) does **not** have the phone up. Those files stay the walk rests. Do not point standing LIVE at them.
- There is no feet-together phone-up cell on `jada-iso-pass1.png`. Standing LIVE therefore uses the phone-up plant of that facing, the same pixels as the walk: `se_0.png` (SE), `walk/live/ne_0.png` (NE), `walk/live/nw_0.png` (NW). SW and W mirror `se_0`. N borrows the NE plant. E and S borrow `se_0`. Review stills are `stand_*_live.png`, not the older `idle_*_live.png` shots.
- How the phone-up set is selected: `LevelBase.is_live` is set by `go_live()`. Episode 1 Escalate and Extreme call that (`ESCALATE_GOES_LIVE`, `EXTREME_GOES_LIVE`). Neutral does not. `Player.sync_pose` turns the phone-up wardrobe on when the level is live, heat is viral, or she is in Outburst. Idle and walks both switch. The pink/red tint is still only `sprite.modulate`. Facing snap is unchanged.
- Three asset classes, and which one a playback tweak is allowed to touch, are listed in `ArtSource/_delivery/walk-classic/WARDROBE.md`. Do not rewrite the ArtSource contact sheets to change animation order.
- Review files for this split are `se_normal_*`, `se_live_*`, and the SW/NE/NW twins. Do not review `se_midwalk_*`, `se_notwist_*`, `se_plant_*`, or `jada_walk_se_motion.gif` as the current normal walk. `se_midwalk_*` is the earlier capture of the locked phone plants.
- Lacking drawn walk frames: N, E, S, W (single poses only). Also lacking: a no-phone left-foot plant for SE, NE, and NW.
- Colours: NW/SE still carry the original anti-aliased colours; reduce to the 16-colour palette by hand in Piskel.

## Facing ↔ travel

The walk sprites face the **screen diagonals** (back-¾ / front-¾), not the shallow 2:1 tile edges. When that cycle plays, world travel is that same screen vector. Do not aim a diagonal cycle along a one-axis grid step.

| Facing | Plays (normal / LIVE) | Travel (screen, +y down) | Keyboard |
|--------|--------|--------------------------|----------|
| NE | `walk_ne` / `walk_ne_live` | `Vector2(1, -1)` up and right | up+right |
| SE | `walk_se` / `walk_se_live` | `Vector2(1, 1)` down and right | down+right |
| SW | that SE cycle + `flip_h` | `Vector2(-1, 1)` down and left | down+left |
| NW | `walk_nw` / `walk_nw_live` | `Vector2(-1, -1)` up and left | up+left |

A 2:1 tile step that changes only `gx` or only `gy` is `Vector2(±32, ±16)` = `Vector2(±2, ±1)`, about 26.6° off the screen axis. That is a cardinal (E/N/W/S), not NE/SE/SW/NW. Playing `walk_ne` on that heading looks like she faces upper-right and slides east. `IsoHelper.facing_from_vector` keeps a diagonal name only within 15° of the screen diagonal, and diagonal locomotion snaps velocity onto `IsoHelper.travel_vector`.
