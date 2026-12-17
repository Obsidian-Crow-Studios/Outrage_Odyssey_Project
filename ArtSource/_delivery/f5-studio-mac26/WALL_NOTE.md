# mac26 WALL_NOTE — Ep1 diner walls (distinct corner tips)

**Hold merge** for Supervisor QC + Jeremias confirm.

## Brief
mac25 soft PASS: step-2 paint + flat 2-bay 64×80 parallelograms (cream upper / green-check lower / black posts). Live still reused one corner pair wrong on all four tips.

## Change (minimal — corners + tip placement only)
1. **Kept:** mac25 `wall_se` / `wall_sw` / door / window PNGs and step-2 `_paint_wall_modules` long runs. No SEP7 UV warp. No continuous/span/volume. No TileMap rotate-as-fix.
2. **New native 64×80 corner modules** (same face language as mac25):
   - `wall_corner_south.png` → south out-tip `(FLOOR_W, FLOOR_H)=(12,10)` — SE∩SW, V toward camera
   - `wall_corner_east.png` → east tip `(FLOOR_W, -1)=(12,-1)` — tip to the right
   - `wall_corner_west.png` → west tip `(-1, FLOOR_H)=(-1,10)` — **TRUE H-flip of east** (silhouette is a real mirror)
   - `wall_corner_north.png` → north tip `(-1, -1)` — in-corner / tip-up silhouette
3. **Aliases:** `wall_corner_out` / `wall_corner_outer` → south; `wall_corner_in` / `wall_corner_inner` → north
4. **Paint step:** still **2**. Door `(DOOR_X, FLOOR_H)`, window `KITCHEN_WINDOW` forced.

## Paint ID table (`_make_wall_tileset` / `_paint_wall_modules`)
| ID | Source PNG | Tip / run |
|----|------------|-----------|
| 0 | wall_se | SE runs (step 2) |
| 1 | wall_sw | SW runs (step 2) |
| 2 | door_se | `(DOOR_X, FLOOR_H)` |
| 3 | window_se | `KITCHEN_WINDOW` |
| 4 | wall_corner_south | `(12, 10)` south tip |
| 5 | wall_corner_east | `(12, -1)` east tip |
| 6 | wall_corner_west | `(-1, 10)` west tip |
| 7 | wall_corner_north | `(-1, -1)` north tip |

## Face language
Flat 2:1 parallelograms; cream upper / green-check lower; vertical black posts; transparent diamond foot; nearest; scale 1. Composed from mac25 SE/SW pixels (south/north vertical split; east SE∪SW tip-right; west = H-flip east).

## Self-QC
Live venue/south/east + tip closeups: south / east / west tips each use a distinct native module (not one reused wrong tip). Long runs still read framed bay density (mac25 step 2), not fins. Hold merge pending Supervisor.

## Delivery
`ArtSource/_delivery/f5-studio-mac26/` — venue/south/east + corner tip closeups + cell PNGs + this note.
Box mirror: `/workspace/corner-qc/mac26/`.
