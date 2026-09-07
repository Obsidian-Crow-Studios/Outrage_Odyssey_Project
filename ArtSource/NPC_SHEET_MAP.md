# NPC sheet map — Episode 1 diner (formal greenlight)

**STYLE LOCK:** Pass 2 iso, **2:1 diamond / 45°**, NES / early SNES. HUD untouched.

Desktop paths (copy into the Godot project; binaries are local):

- `godot/assets/npc/` — **28 frames**
- `godot/assets/jada/pass2/` — `jada_walk_se_00..03` + `jada_walk_sw_00..03` (full cycles, f0 flag closed). Keep NE/NW `walk_ne_*` / `walk_nw_*`.

## 28 NPC files

| Role | Idle 4dir | Walk f0 4dir |
|------|-----------|----------------|
| waiter | `waiter_idle_{se,sw,ne,nw}.png` | `waiter_walk_{se,sw,ne,nw}.png` |
| manager | `manager_idle_{se,sw,ne,nw}.png` | — |
| rival | `rival_idle_{se,sw,ne,nw}.png` | `rival_walk_{se,sw,ne,nw}.png` |
| thief | `thief_idle_{se,sw,ne,nw}.png` | — |
| security | `security_idle_{se,sw,ne,nw}.png` | — |

Engine: `IsoFrames.load_npc` → `res://assets/npc/` then `res://assets/npcs/` placeholders. Unique SW frames are used when present (no `flip_h` of SE). Desktop cleaned `rival_idle_sw.png`; `IsoFrames.strip_guides` only punches leftover diamond / dashed crop blobs in the foot box. Do not block F5.

## Jada walks

`jada_walk_se_00.png` … `jada_walk_se_03.png`  
`jada_walk_sw_00.png` … `jada_walk_sw_03.png`  

Fallback if Desktop files are missing: existing `walk_se_00` / `01` and `flip_h` for SW. Idle 4-dir unchanged.

Do not flatten to Pass 1 cardinals. Do not swap in-world portraits.
