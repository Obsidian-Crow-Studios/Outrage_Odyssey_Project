# Diner tiles

**Shipped (Pass 2):** floors + iso walls. 64×32 diamond footprint (`IsoHelper`).
**Not approved:** furniture (booths / tables / counter). Do not place.

| File | Role |
|------|------|
| `floor_a.png` | Orange checker |
| `floor_b.png` | Cream checker |
| `floor_dirty.png` | Cream + spill |
| `floor_mat.png` | Green-border orange rug |
| `floor_sidewalk.png` | Grey 2×2 |
| `wall_sw.png` `wall_se.png` | Both wall axes |
| `wall_corner_in.png` `wall_corner_out.png` | Inside / outside corner |
| `door_se.png` `window_se.png` | SE only — flip_h for SW |
| `temp_floor_*.png` | Unused fallback diamonds |

Source sheet: `ArtSource/tilesets/diner-iso-walls-floors.png`
Slice: floors **64×32**, walls **64×80** (48px rise + 32px footprint).
Builder: `tools/build_diner_iso_tiles.py`
