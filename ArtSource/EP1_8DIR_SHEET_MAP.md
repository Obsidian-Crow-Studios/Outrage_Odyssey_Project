# Ep1 QC bounce art pack — 8-dir + smash + scaled broken

Godot 4.7. Cast: Jada + waiter (x2 share sheet) + manager. No rival/thief/security.

## Characters (8-dir)
Order: n, ne, e, se, s, sw, w, nw
- Jada: idle + walk_f0 → godot/assets/jada/pass2/ (from slices/jada8)
- Waiter: idle + walk_f0 → godot/assets/npc/
- Manager: idle + walk_f0 → godot/assets/npc/
Masters: ArtSource/Jada/jada-8dir-idle-walk.png, ArtSource/npc/waiter-8dir-idle-walk.png, ArtSource/npc/manager-8dir-idle-walk.png

## Jada smash
jada_smash_se_00..04 — kick/swat SE. Master: ArtSource/actions/jada-smash-kick-se.png
Strip includes stool VFX reference; Cursor should fire this anim then swap intact→broken tile (not auto-break alone).

## Broken prop scale
Flag: chair_tipped, plant_toppled, cup_spilled, glass_shards, plate_spill were oversized vs intact.
Rescaled to ~1.15x intact footprint (NEAREST). Replaced in tiles/ and this pack.
Standing cracked/torn booths/counters were already ~1:1.

## Note
f0 walk = one mid-stride per dir (full cycles later if needed).
