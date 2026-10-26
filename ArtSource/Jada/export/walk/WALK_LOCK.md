# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame. The planted shoe sits near x=24 (the cell centre). On the NE stride frames the torso and the forward foot reach up-right of that shoe, so the opaque centroid is not a fixed x.
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Frame order: as in the sheet, 0..N-1.
  - NE: 0-3. **Locked PASS by Jeremias on 2026-10-26.** Do not change these pixels. He bounced the palette-reduced sheet (both shoes on one horizontal baseline). The locked cells are a uniform nearest recut of `ArtSource/Jada/jada-walk-ne-nw.png` top row, factor 6 on every frame, olive floor-diamond removed, real shoes on row y=61, contact foot near x=24.
  - SE: 0-1 only. Same treatment as the NE pass, from the bottom row of `ArtSource/Jada/jada-pass2-4dir.png` (the two drawn front-walk figures). Factor 6, diamond removed, shoes on y=61 near x=24. No third or fourth frame. **Pending Jeremias's eye.**
  - NW: 0-3. Same treatment, from the bottom row of `ArtSource/Jada/jada-walk-ne-nw.png`. Not a mirror of NE. The old 48×64 frame 2 was shorter because that cut used its own scale; the source figure is the same height as the other three, so this recut places it on the shared cell without scaling it up. **Pending Jeremias's eye.**
- Mirrored: SW = the new SE cycle flipped horizontally (flip_h). No other mirrors (NW must not be made from NE). SW has no sheet of its own. **Pending Jeremias's eye.**
- Lacking drawn walk frames: N, E, S, W (single poses only), SE/SW have only 2 frames (no full 4-frame leg-swap).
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
