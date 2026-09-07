# NPC sheet map (Episode 1 diner)

Camera: **2:1 diamond / 45°**. Pass 2 iso, NES/early SNES. HUD untouched.

Drop on Desktop: `godot/assets/npc/` (28 frames). Engine: `IsoFrames.load_npc`.

| Role | Idle 4dir | Walk f0 4dir |
|------|-----------|----------------|
| waiter | yes | yes |
| manager | yes | no |
| rival | yes | yes |
| thief | yes | no |
| security | yes | no |

Files: `{role}_idle_{se,sw,ne,nw}.png` and `{role}_walk_{se,sw,ne,nw}.png`.

Jada walks (separate lock): `godot/assets/jada/pass2/jada_walk_se_00..03.png`, `jada_walk_sw_00..03.png`. Keep NE/NW `walk_ne_*` / `walk_nw_*`.

Diamond crop guides: strip in `IsoFrames.strip_guides` if they remain in alpha.
