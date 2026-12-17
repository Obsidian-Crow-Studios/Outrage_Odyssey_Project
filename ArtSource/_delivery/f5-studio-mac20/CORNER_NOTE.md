# mac20 — full Sep 7 tiled wall TileSet

Hard reject on mac19 (corners-only): Jeremias — does not look like the picture; use the Sep 7 tiled wall set (doorway + window top-right).

## Modules replaced (all under `godot/assets/tiles/diner/`)
| File | Role |
|------|------|
| `wall_se.png` | SE exterior run — cream+green framed panel, black posts, tip diamonds |
| `wall_sw.png` | SW exterior run — mirror framed panel |
| `wall_corner_in.png` | North corners — set language, concave notch |
| `wall_corner_out.png` | South corners — set language, tip diamond footprint |
| `door_se.png` (+ `wall_door_se.png` alias) | South doorway in framed panel |
| `window_se.png` (+ `wall_window_se.png` alias) | Window top-right on framed SE panel |

## Source
- Visual lock: `SEP7_LOCK.png` (Sep 7 12:04 PM chat diner plate named by Jeremias)
- Language: cream upper + green-check lower, black frames/posts, tip diamonds, door opening, window with sill
- Built as native 64×80 TileSet cells (Diamond Down 64×32). No continuous strips, no span painter, no volume hull.

## Captures
- `mac20-sep7-walls-venue.png` / `-south.png` / `-east.png`
- `-door.png` (south) / `-window.png` (kitchen/north window cell)

Hold merge until Jeremias confirms.
