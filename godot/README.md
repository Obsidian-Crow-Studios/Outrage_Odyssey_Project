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

Top-down **45° / isometric** placeholder floor (diamond tiles). Drop real tilesets into `assets/` later and swap the generated floor in `diner_level.gd`.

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
- Jada pose sprites (idle / point / angry / live)

## Layout

```
godot/
  project.godot
  scenes/           # menus, diner, entities
  scripts/          # GDScript gameplay
  assets/jada/      # sliced Jada PNGs
```

## Legacy iOS

The Xcode / SpriteKit app under `../Outrage_Odyssey_Project/` is the old prototype. Prefer this Godot folder for all new work.

## Steam (later)

1. Finish gameplay in Godot  
2. **Project → Export** → Windows Desktop  
3. Create Steamworks app → upload build  

## Art / Aseprite

Keep dropping frames in `../ArtSource/Jada/export/` — then copy into `assets/jada/` (or ask the agent to wire new anims).
