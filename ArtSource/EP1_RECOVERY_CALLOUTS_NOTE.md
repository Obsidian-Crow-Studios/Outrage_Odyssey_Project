# Ep1 diner recovery callouts (studio-led — no Cursor until Jeremias F5-approves)

## Gospel
`ArtSource/EP1_DINER_LAYOUT_LOCK.png` stays the visual target (and future promo still). Do not replace it.

## Failures on main (5058c2d) these callouts fix
1. Hollow / open walls into backdrop
2. Diner floats over city+trees — missing sidewalk+street under/around hull (STREET_PAD thinned)
3. Broken L / gapped counter vs lock’s one continuous top bar

## New Art drops
| Plate | Path |
|-------|------|
| STREET+HULL callout | `ArtSource/callouts/EP1_STREET_HULL_CALLOUT.png` |
| Bar alignment callout | `ArtSource/callouts/EP1_BAR_ALIGNMENT_CALLOUT.png` |
| Godot ref copies | `godot/assets/ref/EP1_STREET_HULL_CALLOUT.png`, `…/EP1_BAR_ALIGNMENT_CALLOUT.png` |

### A) STREET+HULL
- Solid cream + dark-green **opaque** building volume (no skyline through walls)
- Roof + HVAC, door + lanterns
- Continuous **sidewalk ring** under/around footprint
- Dark **street** under the diner — grounded, not floating over trees
- Skyline + trees only beyond the street ring

### B) BAR
- **One continuous** top bar (no gaps / no broken L segments)
- Register on counter
- **2 stools** on customer side (right half)
- Bartender staff-side left half

## Keep (still match — do not replace)
- `tilesets/diner-city-backdrop-plate.png` → `godot/assets/tiles/exterior/ext_city_backdrop_plate.png`
- `tilesets/diner-iso-envelope-kit.png` + `godot/assets/tiles/envelope/`
- `tilesets/diner-iso-exterior-sidewalk-street.png` (street/sidewalk kit — wire full pad; do not thin STREET_PAD for zoom)

## Wire rule for Supervisor QC
Art callouts = layout truth. Envelope + city plate assets stay. Replace only misleading wire references; no new Cursor until Jeremias F5-approves.
