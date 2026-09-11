# Ep1 exterior fill + envelope

Visual target: `ArtSource/EP1_DINER_LAYOUT_LOCK.png` (promo still OK).

## 1) Backdrop (fills exterior void)
| Drop | Path |
|------|------|
| ArtSource | `tilesets/diner-city-backdrop-plate.png` (1280×720) |
| Godot | `godot/assets/tiles/exterior/ext_city_backdrop_plate.png` (same file — replace thin stamp) |

Dusk sky + layered skyline + tree line under buildings. Meant to cover the charcoal outside the diner hull, not a ~148px horizon strip. Palette/mood match lock plate.

## 2) Building envelope kit
| Drop | Path |
|------|------|
| ArtSource master | `tilesets/diner-iso-envelope-kit.png` |
| Godot slices | `godot/assets/tiles/envelope/` |

Slices (RGBA, white keyed):
- `env_roof_smooth` / `env_roof_gravel` / `env_slab_a` / `env_slab_b` — roof plane
- `env_hvac` — rooftop unit
- `env_door_a` / `env_door_b` — entrance door
- `env_lantern_l` / `env_lantern_r` — wall lanterns
- `env_wall_panel` / `env_wall_window` — cream + dark-green exterior panels
- `env_trim_a` / `env_trim_b` — trim
- `env_corner_a` / `env_corner_b` — corners
- `env_stairs_a` / `env_stairs_b` — stoop / step-up
- `env_extra3` / `env_extra4` — spare panel bits
- `env_sheet_master.png` — full keyed sheet if grid names don't match a piece

Cursor wires to lock envelope (roof+HVAC, door+lanterns, cream/green panels). Furniture/bar/booths stay F5#8 — this pack is skyline + envelope only.

## Pack
`ep1-exterior-fill.tgz` on Desktop next to ArtSource.
