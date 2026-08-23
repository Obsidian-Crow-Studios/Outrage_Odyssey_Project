# Approved Jada (Pass 2)

Art Director wire. Diamond footprint, 45° / 2:1 iso. **These two sheets only.**

## `jada-pass2-4dir.png` — 2×4, 1536×1024

| Cell | Use |
|------|-----|
| Top row L→R | Idle **SW, NW, SE, NE** |
| Bottom col 0 | Walk **SW** (1 frame) |
| Bottom col 1 | Walk **SE** (1 frame) |
| Bottom col 2–3 | **IGNORE** (front repeats) |

## `jada-walk-ne-nw.png` — 2×4, 1536×1024

| Row | Use |
|-----|-----|
| Top | Walk **NE** frames 0–3 |
| Bottom | Walk **NW** frames 0–3 |

Slice: `python3 tools/slice_jada_pass2.py` → `godot/assets/jada/`

Do not flatten to Pass 1 or old portraits. Portraits are pose fallback only.
