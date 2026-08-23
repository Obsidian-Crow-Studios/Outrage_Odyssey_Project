# Outrage Odyssey — Godot

Desktop / Steam-ready port of the SpriteKit prototype. **This is the active project.**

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

**Pass 2 kit:** 45° / 2:1 iso. Jada idle 4-dir + walk SW/SE/NE/NW. Diner floors, walls, intact furniture, and broken outburst swaps (SE + flipped SW). See `../ArtSource/ART_PIPELINE.md`.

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
- Jada idle 4-dir + walk (approved iso sheet); portraits only for missing poses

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
