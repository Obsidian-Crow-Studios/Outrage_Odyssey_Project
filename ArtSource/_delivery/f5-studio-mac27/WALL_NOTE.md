# mac27 WALL_NOTE — Ep1 diner walls (tip abut fix)

**Hold merge** for Supervisor QC + Jeremias confirm. No git commit/push.

## Brief
mac26 bounce: tips read as **wings** / floating chevrons and did not line up with walls or flooring. Root cause: tip PNGs used SW_L|SE_R peak composition (diamond-top AND diamond-bottom) instead of end-cap strips that abut mac25 bay ends.

## Change (tip PNG pixels only)
1. **Kept frozen (untouched):** mac25 `wall_se.png` / `wall_sw.png` / door / window PNGs; step-2 SE/SW paint in `_paint_wall_modules`; tip placement map IDs 4–7 at south/east/west/north cells; door/window forced cells.
2. **Rebuilt native 64×80 tip modules** by cutting/compositing end-cap strips from mac25 `wall_se` / `wall_sw`:
   - `wall_corner_south.png` → `(12,10)` — **SE_L | SW_R** (valley). Left end abuts SE(10,10) right; right end abuts SW(12,8) left. Cream/green split Y continuous (cream_h=24). Bottom follows bay floor-edge slant (not peaked chevron).
   - `wall_corner_east.png` → `(12,-1)` — same **SE_L | SW_R** construction (continues north SE run + east SW face). Not a free wedge.
   - `wall_corner_west.png` → `(-1,10)` — **TRUE H-flip of east** (silhouette is a real mirror).
   - `wall_corner_north.png` → `(-1,-1)` — **SE_R | SW_L** tip-up / in-corner abutting SE(0,-1)+SW(-1,0).
3. **Aliases:** `wall_corner_out` / `outer` → south; `wall_corner_in` / `inner` → north.
4. No TileMap rotate. No SEP7 UV. No continuous/span/volume. No paint-step change.

## Tip → cell map
| ID | Source PNG | Cell |
|----|------------|------|
| 0 | wall_se (frozen mac25) | SE runs step 2 |
| 1 | wall_sw (frozen mac25) | SW runs step 2 |
| 2 | door_se (frozen) | `(DOOR_X, FLOOR_H)` |
| 3 | window_se (frozen) | `KITCHEN_WINDOW` |
| 4 | wall_corner_south | `(12, 10)` south tip |
| 5 | wall_corner_east | `(12, -1)` east tip |
| 6 | wall_corner_west | `(-1, 10)` west tip |
| 7 | wall_corner_north | `(-1, -1)` north tip |

## Abut fix (vs mac26 wing)
- mac26 south silhouette: edge tops y=36, center y=20 → **PEAK** (floating diamond / wings).
- mac27 south silhouette: edge tops y=4, center y=19 → **VALLEY** (outer tip drops toward camera, sits on Diamond Down corner).
- Pixel seam mock SE↔tip and tip↔SW: **Δtop=0 Δbot=0**; cream band height 24px continues across join.

## Self-QC
Tips no longer read as separate wing chevrons; cream/green/posts continue across bay→tip join; bottoms follow SE/SW floor-edge slant; long runs still mac25 framed bays (untouched). Hold merge pending Supervisor.

## Delivery
`ArtSource/_delivery/f5-studio-mac27/` — venue/south/east + corner tip closeups + tip cell PNGs + this note.
Box mirror: `/workspace/corner-qc/mac27/`.
