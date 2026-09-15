# Art Director — Ep1 sprite cuts (plate match)

Jeremias / studio `ep1-plate-match` · 2026-09-15

Full spec: **`ArtSource/EP1_SPRITE_SHEET_SPEC.md`**

### Do now
1. **Re-cut diner walls → 64×80** (floor diamond is 64×32). Replace oversized gospel slices in `godot/assets/tiles/diner/wall_*.png`. Same cream+green look; kill black end-caps + transparent dark speckles.
2. **Re-cell 8-dir + smash + waiter/manager** onto uniform canvases (see spec). Export masters as **RGBA**.
3. **Leave alone:** Pass2 Jada `48×64` idle/walk wire; floor tiles; portrait `Jada*.png` style.

### Do not
- Restyle / recolor / Imagine-reroll locked Jada.
- Change iso ratio (stay 2:1).
- Trim each frame to a unique bbox.

Godot import tightened (`fix_alpha_border`, nearest, lossless) — cannot fix wrong aspect by resize alone.
