# Ep1 soft bounce (clean only) — 2026-09-15

## 1) Walls — thicker joins @ 64×80
- Regenerated cream+green iso walls via thickened `paint_wall` (thick 10→16, no vertical black end-caps)
- 1–2px morphological close for opaque face (less SE/SW seam)
- Same canvas **64×80**; floors untouched

Drop: `godot/assets/tiles/diner/wall_*.png` (+ door_se / window_se aliases)

## 2) Character feet — punch black speckles
- Waiter/manager stay **128×240**
- Jada 8-dir stay **96×224**
- Pure-black / fringe speckles punched to `(0,0,0,0)` especially foot zone
- Pass2 **48×64** wire left alone

Drop: `godot/assets/npc/`, `godot/assets/jada/pass2/jada_*`
