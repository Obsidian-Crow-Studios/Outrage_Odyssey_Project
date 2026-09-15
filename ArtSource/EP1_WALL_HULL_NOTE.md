# Ep1 wall hull wiring — mac11

Supervisor QC FAIL on mac10: band-textured hull still read as segmented.
Gospel visual: `EP1_DINER_LAYOUT_LOCK` + `EP1_STREET_HULL_CALLOUT` — one cream+green wall, continuous top edge, aligned green band around corners.

## What changed vs mac10

`godot/scripts/diner_level.gd`

- **mac10** sampled iso-tile *rows* into repeating cream/green band textures and UV-mapped them per face. Those rows contain the diamond stair-step, so close-cams showed jagged green, vertical UV seams, and a white north-corner gap (0.12 radial inset + mismatched N vs E wainscot/height). Dark gray squares were `_add_hull_window` quads on the inner faces.
- **mac11** visible hull is a **solid sealed volume**: paint colors averaged from `wall_se` / `wall_sw`, one wainscot + inner height on N/E/W, shared room-ring corners (no 0.12 gap), 1.5px face overlap, no interior window quads. South stays the short dollhouse cutaway (keep mac10 south approach).
- **Hidden ring:** `_place_wall_ring` + `_place_kitchen_l` still stamp integer cells (QC `kitchen_l` + blockers), then `_hide_envelope_wall_sprites()`.
- Floor tiles, Pass2 Jada, staff modulate.a=1 — untouched.

## Why stamps *and* mac10 bands failed

Full-face cream is a 64px-wide rectangle on each module. Iso cell pitch is 32×16. Visible stamps = staircase of cream rectangles. Sampling those tiles as face textures copies the staircase into the hull.

## Capture

`ArtSource/_delivery/f5-studio-mac11/` (`OO_CAPTURE=1 OO_CAPTURE_LAYOUT=1`):

- `OO_CAPTURE_wall_hull_venue.png` — full diner; continuous cream+green, no picket, no window squares
- `OO_CAPTURE_wall_hull_north.png` / `_east.png` / `_south.png` / `_kitchen.png` — north miter + aligned green band + cutaway door
