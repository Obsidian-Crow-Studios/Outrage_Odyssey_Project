# Episode 1 diner bounce — diagnosis (Godot 4.6 / `main`)

**This PR is diagnosis only.** Reproduce + this file + `diagnosis_artifacts/`. No shippable drop, no “good enough” partial asset commit, no collision rewrite.

**Reproduce:** clean checkout of `main` → Godot **4.6.stable** → open `godot/` → F5 → **Start — Diner**.  
**Engine used here:** `4.6-stable (official)` `89cea1439`, GL Compatibility / OpenGL 3 + llvmpipe.

Jeremias’s bounce after a Desktop pull is **reproduced on a clean `main` clone**. It is not a Godot 4.7 mismatch and not a missing diner layout. The F5 diner **does boot**. What fails is the Desktop-local lock (audio + NPC sheets + full Jada walk strips) plus undersized / ignored collision.

### Ship gate (locked — later rebuild only)

A later Episode 1 rebuild **does not ship** until **all three** pass. Do not land art without collision, collision without the demo loop, or a half-drop of wavs/NPC frames “so F5 isn’t silent.”

| # | Gate | Fail on current `main` |
|---|------|-------------------------|
| **1** | **Art / sound** match locked sheets + cue list | NPC lock frames absent (placeholders). Desktop Jada walk strips absent. **0 wavs** in git. |
| **2** | **Ordered layout + collision** | Tiny circle blockers; chairs/stools unblocked; NPCs ignore physics; y-sort/scale soup. |
| **3** | **slight → Heat → Live → Outburst** demo loop | HUD/Live/Outburst *code* runs, but silent, overlapping, and on placeholder staff — not a shippable demo. |

**Shippable cast for that rebuild (locked):** **Jada + two waiters + manager only.** Rival, thief, and security are **deferred**. Current `main` still *spawns a rival* (and can spawn thief/security mid-loop) — that surplus is diagnosed below and is **out of scope** for the next shippable drop.

**Shippable stage (locked):** booths + service counter + stools; tight readable floor plan; real collision.  
**Outburst (locked):** full intact → broken furniture set per GDD — not a subset.

---

## Verdict (for Supervisor QC)

| Symptom | Reproduced? | Root cause | Trivial wiring fix? |
|---------|-------------|------------|---------------------|
| No sound | **Yes** | **0 `.wav` files in git** (never committed). `GameAudio` no-ops when `ResourceLoader.exists` is false. | No — binaries live only on Desktop. |
| Characters completely different | **Yes for NPCs; no for Jada** | `godot/assets/npc/` is empty (README only). Engine falls back to `godot/assets/npcs/*.png` 48×64 blobs. Jada **is** Pass 2 slices from `ArtSource/Jada/jada-pass2-4dir.png`. | No — 28 Desktop NPC frames are not in the repo or `ArtSource/`. |
| Jada walks through everything | **Yes (visual)** | Collision **exists** (62 `StaticBody2D`s) but furniture circles are **r=11** vs 53–80px sprites; chairs/stools have **no** blockers; NPCs ignore physics. Probe stopped **21px** from table center (r=10 + r=11). | No — needs footprint colliders, not a path typo. |
| NPC movement jittery / random | **Yes** | Waiters `approach_player` in a 48–96px band (chase then peel to patrol). `Area2D` + `global_position +=` (no world collision). Placeholder walk is `synthesize_walk` (±3px) **plus** sine bob (±3.5px). | No — patrol/approach redesign. |
| No order to the scene | **Yes** | Combo of placeholder NPCs, Jada at **2×** scale vs unscaled props, y-sort by node origin (cell center) while sprites overhang, NPCs walking through furniture. | No — not a single wiring bug. |
| Environmental mechanics “screwed” | **Partial** | Outburst 1:1 swaps + extras **do run** (cracked tables, spills). Loot/Live/Heat HUD work. Feel is wrong because of overlap, missing smash SFX, and NPCs on tables. | No. |

**Do not treat this as “placeholders shipped instead of diner tiles.”** Floors, walls, booths, counters, and furniture **are** slices of the locked `ArtSource/tilesets/` sheets. The wrong characters are **staff/rival**, not Jada or the booth kit.

### Surplus cast on current `main` (keep diagnosing; out of shippable drop)

F5 today still puts a **rival** on the floor and can spawn **thief / security** during the loop. That is part of the bounce (placeholder blobs, jitter, walking through furniture). It is **not** in the next shippable Episode 1 drop.

| Role | Current `main` F5 | Next shippable drop |
|------|-------------------|---------------------|
| Jada | yes | **in** |
| Waiter ×2 | yes | **in** |
| Manager | yes | **in** |
| Rival | spawned `_cell_world(10, 8)`, patrols | **deferred — out of scope** |
| Thief | can spawn on loot drop | **deferred — out of scope** |
| Security | can spawn on Extreme / HP hit | **deferred — out of scope** |

Do not strip rival from this diagnosis. Do not add rival/thief/security to the rebuild that has to pass the three ship gates.

---

## 1. Hard reproduce (this checkout)

Commands:

```bash
# Godot 4.6 only
godot --path godot/          # F5 → Start — Diner
OO_CAPTURE=1 godot --path godot/ res://scenes/levels/diner.tscn
python3 tools/inventory_ep1.py
```

Evidence (this PR):

| File | What it shows |
|------|----------------|
| `diagnosis_artifacts/f5_main_menu.png` | F5 main menu → **Start — Diner**. |
| `diagnosis_artifacts/01_venue_full.png` | Whole venue. Pass 2 Jada. Four blob NPCs. Jada already overlapping a chair/table. |
| `diagnosis_artifacts/f5_jada_through_chair.png` | Manual WASD/click: Jada inside chair/table; placeholder NPC on a stool. |
| `diagnosis_artifacts/f5_diner_bounce_demo.mp4` | ~57s F5 walkthrough (menu → diner → walk through furniture). |
| `diagnosis_artifacts/01b_jada_into_table.png` | Auto-walk onto center 2-top; body inside table/chair. |
| `diagnosis_artifacts/03_npc_moving.png` | Placeholder waiters/manager/rival clustered; NPC on furniture. |
| `diagnosis_artifacts/04_going_live.png` | Live HUD works; still silent; still overlapping. |
| `diagnosis_artifacts/05_outburst.png` | Outburst swaps (cracked tables, spills) fire; Jada ghosted through booth. |
| `diagnosis_artifacts/02_jada_frame_a.png` | In-engine Jada walk slice = locked Pass 2 character (fringe pixels from RGB sheet key). |
| `diagnosis_artifacts/engine_npc_placeholder_*.png` | `assets/npcs/` blobs actually drawn. |
| `diagnosis_artifacts/qc_report.json` | Collision probe + missing-asset counts. |
| `diagnosis_artifacts/asset_inventory.json` | Git inventory: **0/28** NPC lock frames, **0/9** SFX, **0** diner BGM, **0** `jada_walk_se/sw_00..03`. |
| `diagnosis_artifacts/godot_console_warnings.txt` | Missing SFX/BGM paths + NPC fallback to `assets/npcs/` during capture. |

### Collision probe (qc)

```
dist_to_table_center = 21.25
visually_overlapping_if_lt_28 = true
static_blockers = 62
player radius = 10, furniture blocker radius = 11
```

Physics **did** stop Jada ~21px from the cell origin. The booth/table sprite is much larger, so she still reads as inside the furniture.

---

## 2. Art: in-engine vs `ArtSource/` locked sheets

### Jada — shipping the locked Pass 2 slices (incomplete walk)

| Lock | In git `godot/assets/jada/pass2/` |
|------|-----------------------------------|
| Idle SE/NE/SW/NW from `jada-pass2-4dir.png` | **Present** (48×64 RGBA) |
| Walk SE 2 frames + NE/NW 4 frames | **Present** (`walk_se_00/01`, `walk_ne_*`, `walk_nw_*`) |
| Desktop `jada_walk_se_00..03` + `jada_walk_sw_00..03` | **Absent** (never in git). Engine aliases `jada_walk_se_00` → `walk_se_00` (2-frame cycle) and **flip_h** for SW. |

`IsoFrames.load_jada` prefers `pass2/` then `jada/`. Old portraits (`Jada_*.png`) are **not** used in-world (`player.gd` comment + `SHEET_MAP.md`).

Jada looking “wrong” on Desktop after pull is likely **scale + overlap + dirty fringe**, not a portrait swap. Compare `ArtSource/Jada/jada-pass2-4dir.png` with `diagnosis_artifacts/engine_jada_idle_se.png`.

### NPC — **placeholders, not locked sheets**

Lock (`ArtSource/NPC_SHEET_MAP.md`, `godot/assets/npc/README.md`): **28 frames** named `{role}_idle_{dir}.png` / `{role}_walk_{dir}.png` in `godot/assets/npc/`.

| Path | On `main` |
|------|-----------|
| `godot/assets/npc/*.png` | **None** (README only) |
| `ArtSource/` NPC sheet PNG | **None** |
| `godot/assets/npcs/{waiter,manager,rival,thief,security}.png` | **Present** (~350B, 48×64, one pose each) |

`IsoFrames.NPC_DIRS` = `assets/npc/` then `assets/npcs/`. `load_npc_cycle` appends `{role}.png`, so every facing loads the same blob; `make_walk_cycle` → `synthesize_walk` bobs that one texture.

Git history: commit `27ebeaa` **wired** Desktop NPC paths and explicitly said placeholders remain if Desktop PNGs are not in the checkout. **Those PNGs were never committed.**

Current `main` still instantiates a **rival** in `_spawn_cast` (plus thief/security during the loop). Shippable rebuild cast is **Jada + 2 waiters + manager only** — rival/thief/security stay diagnosed here and stay **out of that drop**.

### Tiles / furniture — locked sheets **are** what F5 draws

| Sheet | Slices in git |
|-------|----------------|
| `ArtSource/tilesets/diner-iso-walls-floors.png` | `godot/assets/tiles/` + `tiles/diner/` |
| `diner-iso-furniture.png` | `godot/assets/props/` + `tiles/diner/` |
| `diner-iso-furniture-broken.png` | same |

`diner_level.gd` `_tex()` searches `tiles/diner/`, `tiles/`, `props/`. Booth/counter/register in screenshots match the furniture sheet (orange/green diner kit), not `temp_floor_*`.

Source furniture/Jada sheets are **RGB** (flattened checker/white). The slicer keys light grey/white; leftover fringe/`black_opaque` pixels remain on some slices (visible around Jada). That is a slice-quality issue, not a wrong sheet.

---

## 3. Audio — wavs exist only Desktop-local

| Cue | Git |
|-----|-----|
| 9× `godot/assets/sfx/sfx_*.wav` | **0 files** (README only) |
| 14× `godot/assets/music/bgm_*.wav` | **0 files** (README only) |
| `git log -- '*.wav'` | **never added** |
| `.gitignore` | does **not** ignore `*.wav` — they were simply never committed |

`godot/scripts/game_audio.gd` (pre-existing): *“WAV binaries live locally (Desktop / Mac). Missing files stay silent so F5 still runs.”*  
`godot/assets/music/README.md`: *“Looping beds on Jeremias's Mac … untracked locally.”*  
Tarball `4be3fc6`: *“Copy Desktop wavs, npc Pass2 PNGs, and jada_walk strips back after overwrite.”*

After a **clean pull/clone** (or extracting `outrage-diner-pr4-godot.tgz` onto a machine that does not still have those untracked files), F5 is silent.

Capture log `godot_console_warnings.txt` / `godot_diner_capture.log` lists every missing SFX/BGM path the autoload looks up. This PR does **not** add wavs.

**Note:** this cloud VM also has no ALSA device (`All audio drivers failed, falling back to the dummy driver`). That is environment-only. On Desktop the product bug is missing files, not a missing sound card.

---

## 4. Collision / y-sort

### What is wired

- Player: `CharacterBody2D`, layer 1, **mask 2**, `CircleShape2D` **r=10**, `move_and_slide()`, `MOTION_MODE_FLOATING`.
- Furniture/walls: runtime `StaticBody2D` layer **2**, `CircleShape2D` **r=11** (props) / **r=20** (walls).
- `diner.tscn` + `Actors`: `y_sort_enabled = true`. Floor `TileMapLayer` `z_index = -10`.

### Why Jada still walks through the diner

1. **Radius vs sprite.** Table 53×55, booth 80×72, Jada drawn at **scale 2** (96×128). A 21px stop from the **cell origin** still leaves her inside the art.
2. **Many props are not solid.** Chairs, stools, plates, glasses, cups, menu: `solid=false` and **not** in `SOLID_PROPS` → no blocker (`diner_level.gd` `_place_prop`).
3. **Lane holes.** `_add_blocker` skips `gx == DOOR_X && gy >= 10` and **the entire `gy == SERVICE_Y` (3) interior**.
4. **NPCs do not collide.** `npc.tscn` is `Area2D`, `collision_mask = 0`, `monitoring = false`. Movement is `global_position +=` in `_process`. They walk through booths, Jada, and each other.
5. **Y-sort origin mismatch.** Props sort at **cell center**; characters sort at node origin with `FOOT_OFFSET = -32` and 2× scale. Same-cell table+chair+loot share Y. NPCs on a table share that Y → draw-order soup. This is the “no order” read, not a disabled y-sort flag.

---

## 5. NPC “random” patrol

Not RNG wander. Scripted, but it **looks** random because:

1. **Waiter approach** (`npc.gd`): `approach_player` when distance is in **(48, 96]**. Inside 48px they snap back to patrol, then re-enter range → stutter / orbit Jada. Two waiters both do this → cluster (see `03_npc_moving.png`).
2. **Patrol points punch through furniture** (no physics): e.g. waiter_b `(9,4)→(4,4)→(4,7)→(9,7)` crosses 2-tops; rival `(10,8)→(8,9)→(10,10)→(9,8)` through the plant/booth side.
3. **Placeholder locomotion:** one texture, `synthesize_walk` vertical shift **and** `_apply_walk_bob`. Reads as jitter even when the path is a straight lerp.
4. Manager/rival have no unique facing art, so they “spin” by flip/idle name with the same blob.

`qc_report.json`: `npc_moved=true`, `waiter_delta≈80`, `rival_delta≈58` in ~2s — they **are** moving, just not like diner staff.

---

## 6. What this PR is (diagnosis only)

- `DIAGNOSIS.md`
- `diagnosis_artifacts/` (F5 + QC screenshots, demo video, inventory JSON, Godot log, collision probe)
- `tools/inventory_ep1.py` (re-runnable git vs lock-path inventory)

**No engine/gameplay delta.** No wavs, no NPC sheets, no collider retune, no “commit whatever Desktop files we have so F5 isn’t quiet.”

---

## 7. Recommended fix scope (eventual rebuild — not this PR)

Diagnosis stays first. When a rebuild is authorized, it is **one drop** with this locked scope. Not a half-drop.

| Lock | Required |
|------|----------|
| **Cast** | **Jada + 2 waiters + manager only.** Rival / thief / security deferred (surplus on current `main` stays diagnosed above). |
| **Stage** | **Booths + service counter + stools**, tight readable floor plan, **real collision**. |
| **Outburst** | **FULL** intact → broken furniture set per GDD (not a subset). |
| **Ship gate** | **Art/sound** + **layout/collision** + **slight → Heat → Live → Outburst demo loop** — **all three pass**, or it does not ship. |

Detail (in vs out of that drop):

| Lock | In | Out |
|------|----|-----|
| **Cast** | Jada, **2 waiters**, **manager** | Rival, thief, security (current `main` still spawns a rival at `(10,8)` — surplus; defer) |
| **Stage** | Booths + service counter + stools; tight readable floor plan | Scattered 2-tops / plant clutter that fights collision and camera |
| **Collision** | Real footprints (characters cannot walk through booths/counter/stools) | r=11 circles, unblocked chairs, NPCs that ignore world |
| **Art / sound** | Locked Pass 2 sheets + full cue list (`sfx_*`, diner BGM) actually in the shipped project | Placeholders, silent `ResourceLoader` misses, Desktop-only untracked files |
| **Outburst** | **Full** intact → broken furniture set per GDD | Partial smash / extras-only |
| **Demo loop** | slight → Heat → Live → Outburst, on the shippable cast/stage, with cues | HUD-only loop on blob NPCs through furniture |

Until that rebuild exists, every clean `main` clone will bounce the same way Desktop did after pull. That is expected. Do not paper it with a partial commit.
