# Outrage Odyssey — Godot

Desktop / Steam-ready port of the SpriteKit prototype. **This is the active project.**

## Playable slice (F5)

1. Open this `godot/` folder in Godot 4
2. Press **F5** → main menu
3. **Start — Diner** → Episode 1

Jada is Pass 2 8-bit iso (idle 4-dir; walk SE/SW unique cycles when Desktop `jada_walk_*` is present; NE/NW 4-frame). Floors, walls, and furniture build a readable diner. Outburst (Heat 100) swaps 1:1 broken pieces with smash juice and scatters extra debris. Staff/rival/thief/security load `assets/npc/` when those 28 frames are on disk.

HUD is unchanged (HP, Heat, Clout, objectives, ● LIVE + RecDot, Held).

SFX / BGM load from `assets/sfx/` and `assets/music/` if those wavs are on disk (Desktop 16-bit mono 44.1 kHz). Missing files stay silent; Going Live still ducks BGM when a bed is playing.

Do not start episodes 2–10 from this slice.

## Requirements

- [Godot 4.3+](https://godotengine.org/download) (4.x Standard or .NET — Standard is fine)
- macOS, Windows, or Linux

## Open & run

1. Install Godot 4
2. **Import** → select this folder: `Outrage_Odyssey_Project/godot/`
3. Open `project.godot`
4. Press **F5** (or Play)

Main scene: `scenes/main_menu.tscn` → **Start — Diner**

## View

**Pass 2 kit:** 45° / 2:1 iso. Jada idle 4-dir + walk (`jada_walk_se/sw_00..03` when present; NE/NW 4-frame). Diner floors, walls, intact furniture, and broken outburst swaps (SE + flipped SW). NPC lock: `assets/npc/` (see `../ArtSource/NPC_SHEET_MAP.md`).

SFX one-shots: local files at `assets/sfx/sfx_*.wav` (see `assets/sfx/README.md`). `GameAudio` plays them if present.

BGM loops: `assets/music/bgm_*.wav` — title + diner play on F5; `play_venue(1…10)` looks up the rest. Rival / final boss / ending are hooked. Going Live ducks BGM −6 dB.

## Controls

| Action | Input |
|--------|--------|
| Move | **WASD** or arrows, or **click** ground |
| Interact / steal | **E** / **Space**, or **click** NPC / loot |
| Dialogue | Click a choice button |

## What's ported

- Clout, Heat → Viral Heat (60%), Going Live, Outburst
- Dialogue Neutral / Escalate / Extreme
- Steal / drop / thieves / recover
- Call Lawyer power-up
- Diner Level 1 objectives + win/lose
- Jada idle 4-dir + walk from the approved iso sheets (portraits unused in-world)

## Layout

```
godot/
  project.godot
  scenes/           # menus, diner, entities
  scripts/          # GDScript gameplay
  assets/jada/      # 45° Jada frames (old portraits are TEMP)
  assets/tiles/     # iso tiles (temp_floor_* until approved sheets)
```

## Legacy iOS

The Xcode / SpriteKit app under `../Outrage_Odyssey_Project/` is the old prototype. Prefer this Godot folder for all new work.

## Steam (later)

1. Finish gameplay in Godot  
2. **Project → Export** → Windows Desktop  
3. Create Steamworks app → upload build  

## Art / Aseprite

Keep dropping frames in `../ArtSource/Jada/export/` — then copy into `assets/jada/` (or ask the agent to wire new anims).
