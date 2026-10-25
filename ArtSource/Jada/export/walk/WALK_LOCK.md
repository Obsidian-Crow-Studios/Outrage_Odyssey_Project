# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame. The planted shoe sits near x=24 (the cell centre). On the NE stride frames the torso and the forward foot reach up-right of that shoe, so the opaque centroid is not a fixed x.
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Frame order: as in the sheet, 0..N-1.
  - NE: 0-3. Jeremias bounced the previous pixel lock (the palette-reduced sheet) because the contact frames planted both shoes on one horizontal baseline, so the legs read east / sideways while the torso faced NE. These cells are a uniform nearest recut of the original pass2 sheet `ArtSource/Jada/jada-walk-ne-nw.png` top row (walk NE 0–3), factor 6 on every frame, olive floor-diamond removed, real shoes on row y=61, contact foot near x=24. The older 48×64 pass2 cuts were not dropped in unchanged: each of those was scaled on its own and the diamond tip still sat on y=61.
  - NW: 0-3 re-cut from original walk_nw_0..3 (translate + exact grey guide removal only). Frame 2 is cut smaller in the original (h37 vs 48-50) and needs a hand fix in Piskel; do not scale it.
  - SE: 0-1 (only 2 drawn frames exist).
- Mirrored: SW = SE flipped horizontally (flip_h). No other mirrors (NW must not be made from NE).
- Lacking drawn walk frames: N, E, S, W (single poses only), SE/SW have only 2 frames (no full 4-frame leg-swap).
- Colours: NW/SE still carry the original anti-aliased colours; reduce to the 16-colour palette by hand in Piskel.

## Facing ↔ travel

The walk sprites face the **screen diagonals** (back-¾ / front-¾), not the shallow 2:1 tile edges. When that cycle plays, world travel is that same screen vector. Do not aim a diagonal cycle along a one-axis grid step.

| Facing | Plays | Travel (screen, +y down) | Keyboard |
|--------|--------|--------------------------|----------|
| NE | `walk_ne` | `Vector2(1, -1)` up and right | up+right |
| SE | `walk_se` | `Vector2(1, 1)` down and right | down+right |
| SW | `walk_se` + `flip_h` | `Vector2(-1, 1)` down and left | down+left |
| NW | idle (frame 2 still unwired) | `Vector2(-1, -1)` | up+left |

A 2:1 tile step that changes only `gx` or only `gy` is `Vector2(±32, ±16)` = `Vector2(±2, ±1)`, about 26.6° off the screen axis. That is a cardinal (E/N/W/S), not NE/SE/SW/NW. Playing `walk_ne` on that heading looks like she faces upper-right and slides east. `IsoHelper.facing_from_vector` keeps a diagonal name only within 15° of the screen diagonal, and diagonal locomotion snaps velocity onto `IsoHelper.travel_vector`.
