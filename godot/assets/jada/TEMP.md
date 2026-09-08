# Jada frames

**Approved Pass 2 wire** from `jada-pass2-4dir.png` + `jada-walk-ne-nw.png`.

| Files | Source |
|-------|--------|
| `idle_sw.png` `idle_nw.png` `idle_se.png` `idle_ne.png` | 4-dir sheet, top row L→R: SE, NE, SW, NW |
| `walk_se_0.png` `walk_se_1.png` | 4-dir sheet, bottom two cells (SW = flip_h) |
| `walk_ne_0..3.png` `walk_nw_0..3.png` | back-dir walk sheet |

`python3 tools/slice_jada_pass2.py`

Old `Jada_*.png` portraits = pose fallback only. Not idle/walk.
