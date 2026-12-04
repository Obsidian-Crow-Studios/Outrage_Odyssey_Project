# EP1 Diner Layout Lock (GOSPEL)

**Plate:** `ArtSource/EP1_DINER_LAYOUT_LOCK.png`  
**Status:** Locked 2026-09-11 (studio-led recovery). Wall construction corrected 2026-12-03 to the ring cells on `main` (`96fc19b`). Chat / Cursor soft-pass / QC zoom metrics do **not** override the plate. The no-volume rule overrides the old “cream + green volume” sentence.

## Plate wins

The layout plate is the **only** layout gospel for Episode 1.  
If a close-camera or skyline-readability pass fights the plate, **the plate wins**.  
Floating hull over city/trees = **FAIL**. Hollow walls open to backdrop = **FAIL**. Broken counter islands = **FAIL**.

## Hard rules (must match the plate)

1. **Building sits ON sidewalk + street**  
   Light sidewalk belt, darker street ring with dashed lines, city/trees behind the hull.  
   Not floating. Not a thin banner. Not charcoal void under the floor.

2. **Walls = the approved ring TileSet cells**  
   Shipped hull is `godot/assets/tiles/diner/ring/` (`ne_solid`, `ne_window`, `nw_solid`, `nw_window`, `se_solid`, `se_door`, `se_lantern`, `sw_solid`, and the four `corner_*` cells), placed as scene tiles by `godot/scripts/diner_level.gd` (`_place_wall_tilemap`). Scale 1, nearest-neighbor, no flip and no rotate (`_wall_join_failures`).  
   **2026-10-01 no-volume rule, still in the script:** cream+green volume paint is parked. `_place_wall_fill` only deletes `WallFill`. Do not seal or `WALL_FIT` the ring tiles (file header, lines 38–40). A “solid sealed cream + green volume” is the old wording and is not the wall on `main`.  
   The plate still fails a hollow cutaway and an open corner onto the backdrop. South door and lanterns are ring cells (`se_door`, `se_lantern`), from PR #32. Roof and HVAC stamps are not the visible hull.

3. **ONE continuous bar across the service top**  
   - Single aligned counter run from bar-left through the register.  
   - Bartender LEFT behind the bar (staff side).  
   - Register + exactly **2** customer stools on the drink/register half (RIGHT).  
   - Counters must read as **one** run — not a broken L / island gap.

4. **Exactly 2 booths (L + R)**  
   One booth set left wall, one right wall. No extra south booth rows.  
   Kitchen = recessed **L/alcove register-RIGHT** with cook staging behind it.

## Also locked

- Walkable = **interior only**. Sidewalk / street / city plate = non-walkable art.  
- Cast this pass: bartender + register attendant + kitchen worker (waiter sheet OK) + manager. Deferred cast (rival / thief / security / Law) stays OUT.  
- Food props on tabletops only.  
- Outburst smash = intact→broken on booths/counter/stools, same diamond footprint.

## Demo loop (unchanged)

Slight → Heat → Live → Viral 60 → Outburst smash → Venue Dominated / Bit Ended.  
FOCUS STOLEN / Flavor B deferred.

## Authority

| Source | Role |
|--------|------|
| `ArtSource/EP1_DINER_LAYOUT_LOCK.png` | Visual gospel |
| This file | Written lock |
| `godot/scripts/diner_level.gd` | Shipped wall construction: ring cells, volume paint parked |
| `godot/assets/tiles/diner/ring/` | The wall cells the script stamps |
| `GAME_DESIGN.md` § Ep1 layout | Points here |
| Cursor / soft QC zoom | Must obey plate; never optimize away from it |
