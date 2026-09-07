# Outrage Odyssey Ep1 diner — sheet map (Art Director)

Source of truth: ArtSource gated sheets. Old godot/assets/jada portrait PNGs are NOT this kit.

## Confirm locks
- Jada Pass 2 camera: 2:1 diamond / 45° — YES
- jada-pass2-4dir.png: idle SE/NE/SW/NW + single walk frame per dir
- jada-walk-ne-nw.png: full 4-frame walk NE + NW
- diner-iso-walls-floors / furniture / furniture-broken — YES (SE-biased flip SW in engine)
- STYLE LOCK: NES/early SNES, max 16 colors, indexed PNG

## Output folders (box)
- /workspace/outrage/slices/jada/ (16 frames)
- /workspace/outrage/slices/tiles/ (43 tiles)

## Jada map
From jada-pass2-4dir.png (2x4):
- idle: jada_idle_se/ne/sw/nw.png
- walk stand-ins: jada_walk_se_f0 / ne_f0 / sw_f0 / nw_f0.png
From jada-walk-ne-nw.png (2x4):
- jada_walk_ne_00..03.png
- jada_walk_nw_00..03.png
FLAG: SW/SE full walk cycles are only f0 on the 4dir sheet. NE/NW have full cycles. Regen SW/SE 4-frame walks if engine needs them.

## Tiles map
walls-floors: diner_floor_* (5) + diner_wall_* (6)
furniture intact: diner_booth_* table_* chair stool counter_* kitchen_pass trash prop_* (16)
furniture broken: *_torn *_toppled *_cracked *_tipped *_broken register_open vent_block shards spills (16)
Swap rule: standing damaged can replace intact; toppled/spills are extra footprints.

## Missing staff/NPC (Ep01 cast)
No ArtSource NPC sheets found. Need Imagine: Waiter, Manager, Rival, Thief/Security — Pass 2 iso, STYLE LOCK. Generating next; not in this drop.

## Godot target
godot/assets/jada/pass2/  (do not overwrite portraits)
godot/assets/tiles/diner/
Do not redesign HUD.
