# Jada walk lock (classic iso)

- Cell: 48x64 px, sheets are horizontal strips, frame i at x = i*48.
- Anchor: feet on row y=61 in every frame; body centre x ~22.5 (±1).
- Playback: frame-by-frame, 8 fps, loop. No procedural bob, no shift, no per-frame scaling.
- Frame order: as in the sheet, 0..N-1.
  - NE: 0-3 (approved, locked byte-exact).
  - NW: 0-3 re-cut from original walk_nw_0..3 (translate + exact grey guide removal only). Frame 2 is cut smaller in the original (h37 vs 48-50) and needs a hand fix in Piskel; do not scale it.
  - SE: 0-1 (only 2 drawn frames exist).
- Mirrored: SW = SE flipped horizontally (flip_h). No other mirrors (NW must not be made from NE).
- Lacking drawn walk frames: N, E, S, W (single poses only), SE/SW have only 2 frames (no full 4-frame leg-swap).
- Colours: NW/SE still carry the original anti-aliased colours; reduce to the 16-colour palette by hand in Piskel.
