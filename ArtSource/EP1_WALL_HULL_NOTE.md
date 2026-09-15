# Ep1 wall hull wiring — mac10

Jeremias HARD FAIL on mac9: live walls were stair-step / picket / asphalt V-seams.
Gospel visual: `EP1_DINER_LAYOUT_LOCK` + `EP1_STREET_HULL_CALLOUT` — one cream+green wall, continuous top edge.

## What changed

`godot/scripts/diner_level.gd`

- **Visible hull:** `_place_wall_fill()` again. Faces + pillars textured from cream/green bands sampled out of `wall_se` / `wall_sw` (64×80 full-face tiles already on disk). No Imagine regen.
- **Hidden ring:** `_place_wall_ring` + `_place_kitchen_l` still stamp integer cells (QC `kitchen_l` + blockers), then `_hide_envelope_wall_sprites()`.
- Floor tiles, Pass2 Jada, staff modulate.a=1 — untouched.

## Why stamps failed

Full-face cream is a 64px-wide rectangle on each module. Iso cell pitch is 32×16. Visible stamps = staircase of cream rectangles, not one band.

## Capture

`ArtSource/_delivery/f5-studio-mac10/` (`OO_CAPTURE=1 OO_CAPTURE_LAYOUT=1`):

- `OO_CAPTURE_wall_hull_venue.png` — full diner; continuous cream+green, no picket
- `OO_CAPTURE_wall_hull_north.png` / `_east.png` / `_south.png` / `_kitchen.png` — top edge + wainscot + cutaway door
