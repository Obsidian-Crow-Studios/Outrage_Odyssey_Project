# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame. The planted shoe sits near x=24 (the cell centre). On the NE stride frames the torso and the forward foot reach up-right of that shoe, so the opaque centroid is not a fixed x.
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Frame order: as in the sheet, 0..N-1.
  - NE: 0-3. **Locked PASS by Jeremias on 2026-10-26.** Do not change these pixels.
  - NW: 0-3. **Locked PASS by Jeremias on 2026-10-26.** Do not change these pixels. Not a mirror of NE.
  - SE: 0-1. Jeremias bounced the four-frame pass1 column: walk frames 2 and 3 turn from front-¾ toward profile, so the cycle twisted. Frames 0 and 1 stay front-¾ SE. Frame 0 plants the right shoe and reaches the left foot back. Frame 1 swaps: left shoe forward, right foot back. Same nearest factor 3, planted shoe on y=61 near x=24. The pass2 sheet's two SE walks are both the right-foot stride, so they are not this cycle. **Pending his eye after the twist fix.**
- Mirrored: SW = the SE cycle flipped horizontally (flip_h). No SW sheet. **Pending his eye after the twist fix.** No other mirrors.
- Do not review `jada_walk_se_motion.gif`, `se_plant_motion.gif`, or their SW twins. Those are the rejected spin and the rejected twist. The recapture is `se_notwist_motion.gif` and `sw_notwist_motion.gif`.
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
