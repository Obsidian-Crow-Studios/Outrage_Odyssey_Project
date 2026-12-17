# mac18 — corners from native wall_se / wall_sw pixels

Hard bounce on mac17: remapped old corner geometry (cream caps on strip-style faces) did not match Jeremias’s tiled lock.

## Change (corners only)
- `wall_corner_out` / `wall_corner_in` rebuilt by compositing live `wall_se.png` + `wall_sw.png` (cream top band + green check faces + tip diamond).
- SE/SW long runs **unchanged** (still Sep 15 modules).
- No continuous hull, no span painter.

## Delivery
- `mac18-corner-miter-venue.png` / `-south.png` / `-east.png`
- Sources: `wall_corner_in.png`, `wall_corner_out.png` (also under `ArtSource/tilesets/libresprite/`)

Hold merge until Jeremias confirms.
