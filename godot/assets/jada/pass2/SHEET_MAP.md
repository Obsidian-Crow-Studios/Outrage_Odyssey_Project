# Pass 2 sheet map (Episode 1 diner — Art Director lock)

Camera: **2:1 diamond / 45°**. SE-biased props flip SW in engine.

Do **not** use old portrait PNGs in `godot/assets/jada/` for in-world Jada.

## Jada — `godot/assets/jada/pass2/`

Sliced from `ArtSource/Jada/jada-pass2-4dir.png` + `jada-walk-ne-nw.png`.

| Frames | Notes |
|--------|--------|
| `idle_se.png` `idle_ne.png` `idle_sw.png` `idle_nw.png` | 4-dir idle |
| `walk_ne_00.png` … `walk_ne_03.png` | full NE cycle (`walk_ne_0` aliases) |
| `walk_nw_00.png` … `walk_nw_03.png` | full NW cycle |
| `jada_walk_se_00.png` … `jada_walk_se_03.png` | Desktop full SE walk (falls back to `walk_se_00` / `01`) |
| `jada_walk_sw_00.png` … `jada_walk_sw_03.png` | Desktop full SW walk (else `flip_h` of SE) |

Staff / rival / thief / security: `godot/assets/npc/` (`{role}_idle_{dir}.png`, waiter/rival `{role}_walk_{dir}.png` f0). Placeholders remain in `godot/assets/npcs/`.

## Tiles — `godot/assets/tiles/diner/`

Floors/walls from `ArtSource/tilesets/diner-iso-walls-floors.png`.
Intact + broken furniture from `diner-iso-furniture.png` / `diner-iso-furniture-broken.png`.

Intact: `floor_*`, `wall_*`, `door_se`, `window_se`, booths, tables, chairs, stools, counters, register, hatch, trash, plate/glass/cup, menu, plant.

Broken 1:1 swaps stay in the same diamond: `*_broken`, `table_cracked`. Extra outburst silhouettes: `table_toppled`, `chair_fallen`, `stool_snapped`, `glass_shatter`, `plate_spill`, `cup_spill`, `menu_flat`, `plant_dumped`.

Engine aliases (sliced name ← Art Director name): `booth_double_broken` ← `booth_double_torn`, `booth_single_broken` ← `booth_single_torn`, `stool_snapped` ← `stool_tipped`, `register_broken` ← `register_open`, `block_broken` ← `vent_block`. Files exist under both names.
