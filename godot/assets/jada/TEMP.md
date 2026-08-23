# Jada frames

**Approved camera:** `ArtSource/Jada/jada-iso-pass1.png` — top-down 45°, iso diagonals SW/SE/NE/NW.

Sliced here (PNG, nearest-neighbor):

| Files | Source grid |
|-------|-------------|
| `idle_se.png` `idle_sw.png` `idle_nw.png` `idle_ne.png` | Row 0, cols SE SW NW NE |
| `walk_{se,sw,nw,ne}_0.png` … `_3.png` | Rows 1–4, same column order |

Sheet is 1536×1024, **4 columns × 5 rows**. Slice script: `tools/slice_jada_iso.py`.

Old `Jada_*.png` portraits are **pose fallback only** (point / angry / live / glam / hurt). Do not use them as idle/walk.

Do not wire the earlier rejected Jada JPGs. Floor/wall regen is separate; keep TileMap scaffolding.
