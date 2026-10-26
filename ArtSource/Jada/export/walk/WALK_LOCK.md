# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame. The planted shoe sits near x=24 (the cell centre). On the NE stride frames the torso and the forward foot reach up-right of that shoe, so the opaque centroid is not a fixed x.
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Frame order: as in the sheet, 0..N-1.
  - NE: 0-3. **Locked PASS by Jeremias on 2026-10-26.** Do not change these pixels.
  - NW: 0-3. **Locked PASS by Jeremias on 2026-10-26.** Do not change these pixels. Not a mirror of NE.
  - SE plants stay the two front-¾ strides he soft-passed. `se_0.png` is the right-foot plant and `se_1.png` is the left-foot plant. Those two files are byte-identical to head `552e452`. Do not recut them.
  - SE rest is `se_2.png` only. It is the idle on column 0, row 0 of `ArtSource/Jada/jada-iso-pass1.png`: feet together, same front-¾ facing and wardrobe as the plants. Nearest factor 3, planted shoes on y=61 near x=24. Pass1 walk rows 3 and 4 turn toward profile, so they are not used. The pass2 SE walks are both the right-foot stride, so they are not the rest.
  - Playback is plant, rest, plant, rest: file order `se_0`, `se_2`, `se_1`, `se_2`. The sheet is that playback order. **Pending his eye after the mid frame.**
- Mirrored: SW = that full SE cycle flipped horizontally (flip_h), including the rest. No SW sheet. **Pending his eye after the mid frame.** No other mirrors.
- Do not review `se_notwist_*`, `se_plant_*`, or `jada_walk_se_motion.gif` (or the SW twins). The recapture is `se_midwalk_*` and `sw_midwalk_*`.
- Lacking drawn walk frames: N, E, S, W (single poses only).
- Colours: NW/SE still carry the original anti-aliased colours; reduce to the 16-colour palette by hand in Piskel.

## Facing ↔ travel

The walk sprites face the **screen diagonals** (back-¾ / front-¾), not the shallow 2:1 tile edges. When that cycle plays, world travel is that same screen vector. Do not aim a diagonal cycle along a one-axis grid step.

| Facing | Plays | Travel (screen, +y down) | Keyboard |
|--------|--------|--------------------------|----------|
| NE | `walk_ne` | `Vector2(1, -1)` up and right | up+right |
| SE | `walk_se` | `Vector2(1, 1)` down and right | down+right |
| SW | `walk_se` + `flip_h` | `Vector2(-1, 1)` down and left | down+left |
| NW | `walk_nw` | `Vector2(-1, -1)` up and left | up+left |

A 2:1 tile step that changes only `gx` or only `gy` is `Vector2(±32, ±16)` = `Vector2(±2, ±1)`, about 26.6° off the screen axis. That is a cardinal (E/N/W/S), not NE/SE/SW/NW. Playing `walk_ne` on that heading looks like she faces upper-right and slides east. `IsoHelper.facing_from_vector` keeps a diagonal name only within 15° of the screen diagonal, and diagonal locomotion snaps velocity onto `IsoHelper.travel_vector`.
