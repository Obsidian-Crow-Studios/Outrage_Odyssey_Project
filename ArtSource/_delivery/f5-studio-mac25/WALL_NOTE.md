# mac25 WALL_NOTE — Ep1 diner walls (wiring density)

**Hold merge** for Supervisor QC + Jeremias confirm.

## Brief
mac24 process soft PASS (no UV warp; upright cream/green framed cells) but LIVE HARD FAIL: stacked shingle/sawtooth from stamping a wide face on every diamond.

## Change (minimal density fix — not a style/UV flip)
1. **Face width:** native 64×80 SE/SW modules are **flat 2:1 parallelogram 2-bay faces** (~full 64px opaque width). Top edge slant **rise 32 over run 64** so neighbors meet at double Diamond Down pitch. Cream upper / green-check lower / vertical posts at bay edges. Transparent diamond foot above face. **No SEP7_LOCK UV warp.**
2. **Paint step:** `_paint_wall_modules` paints SE/SW at **step 2** (`range(..., 2)`). Door / kitchen window / corners forced on exact cells (`DOOR_X=6`, `KITCHEN_WINDOW=(9,-1)`).

## Kept
- TileSet isometric Diamond Down, nearest, scale 1, texture_origin for 64×80
- TileMap modules only — no continuous/span/volume, no strip UV donors
- Pass2 Jada freeze

## Self-QC
Live venue/south/east: wall runs read as **framed panel bay runs** abutting along the iso edge — **not** stacked fins/shingles. Hold merge pending Supervisor.

## Delivery
`ArtSource/_delivery/f5-studio-mac25/` — mac25-venue/south/east/door/window + cell PNGs + this note.
