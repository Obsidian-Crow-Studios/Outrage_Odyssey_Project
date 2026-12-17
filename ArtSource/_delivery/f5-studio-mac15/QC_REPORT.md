# mac15 QC — continuous exterior hull

**Result: PASS** (SE/SW exterior continuous tops; outer ring; no span/Sprite2D hull)

## Captures
Dir: `ArtSource/_delivery/f5-studio-mac15/`
- `OO_CAPTURE_wall_hull_venue.png` (+ mac15-continuous-walls.png alias)
- `OO_CAPTURE_wall_hull_north.png` (SE/SW north join)
- `OO_CAPTURE_wall_hull_east.png` (SE exterior run)
- `OO_CAPTURE_wall_hull_south.png` (SW exterior + door corner)
- `OO_CAPTURE_wall_hull_kitchen.png`
Also tilemap-named duplicates from OO_CAPTURE shot list.

## Gate checks
| Check | Result |
|-------|--------|
| SE exterior continuous top (no stair/picket) | PASS |
| SW exterior continuous top (no stair/picket) | PASS |
| Outer ring (street/sidewalk outside) | PASS |
| Scale 1 / nearest | PASS |
| No grey volume hull / no visible Sprite2D wall ring | PASS |
| Door/window/corners separate on ring | PASS |

## Kitchen stem
`_paint_wall_modules` does **not** `set_cell` KITCHEN_L / KITCHEN_L2 (comment: interior — no continuous).
`_place_kitchen_l` still places blockers + hidden QC probes only; its comment claiming "Visible kitchen stem is wall_sw_continuous TileMap cells" is **stale**.
No continuous exterior modules on kitchen stem.

## Cell counts (TileMap Modules layer)
- SE continuous: 22 (N+S minus door+window)
- SW continuous: 20 (W+E outer only; kitchen stem not painted)
- door 1, window 1, corners 4
- **Total: 48 cells**

## Residual risks
- Corner modules (`wall_corner_in` / `wall_corner_out`) still flat-top black caps vs continuous rails.
- North lantern stamps can leave small cream gaps at joins (envelope, not hull modules).
- Stale `_place_kitchen_l` comment vs paint (cosmetic).
