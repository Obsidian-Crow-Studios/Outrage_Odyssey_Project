# f5-studio-mac10 — continuous wall hull

## Wiring
- Visible: `_place_wall_fill()` textured from `wall_se` / `wall_sw` cream+green bands
- Hidden: integer ring stamps @ `WALL_STAMP_STEP 1.0` (QC `kitchen_l` + blockers)
- No densify / WALL_FIT / fractional abut
- Pass2 Jada / staff opacity freeze / floor 64×32 untouched

## Visual QC (vs lock + STREET+HULL)
- Venue: one cream+green volume, **continuous top edge**, no picket/sawtooth, no asphalt V-seams
- South: short cutaway + door/lanterns; sidewalk ring; street under assembly
- Kitchen L stem is a continuous face (not two iso modules)
- Bar / booths / Jada opaque — unchanged aside from walls

## Shots
- `OO_CAPTURE_wall_hull_venue.png` (+ `01_venue_full.png`)
- `OO_CAPTURE_wall_hull_north.png` / `_east.png` / `_south.png` / `_kitchen.png`
- Layout set: bar, kitchen, jada, booths

## Soft
- Gospel: `ArtSource/EP1_WALL_WIRING_GOSPEL.md`
- Note: `ArtSource/EP1_WALL_HULL_NOTE.md`
