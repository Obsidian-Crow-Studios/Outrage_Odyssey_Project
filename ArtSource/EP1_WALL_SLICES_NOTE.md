# Ep1 diner wall slices (Jeremias bounce)

Source gospel: `ArtSource/tilesets/diner-iso-walls-floors.png` (cream upper + green lower iso sheet).
NOT envelope `env_wall_panel` (that is not iso-angled).

## Drop → `godot/assets/tiles/diner/`
| File | Use |
|------|-----|
| `wall_se.png` | Straight SE face |
| `wall_sw.png` | Straight SW face |
| `wall_corner.png` / `wall_corner_inner.png` | Interior corner |
| `wall_corner_outer.png` | Outer corner |
| `wall_door.png` / `wall_door_se.png` | Door opening (SE) |
| `wall_window.png` / `wall_window_se.png` | Window (SE) |

Also sliced floors (optional): `floor_check_orange`, `floor_check_cream`, `floor_spill`, `floor_border_green`, `floor_metal`.

Replace tiny/broken wall PNGs. Stamp real sprites — no polygon fills.
