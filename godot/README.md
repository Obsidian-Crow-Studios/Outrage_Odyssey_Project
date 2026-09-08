# Outrage Odyssey — Godot

Desktop / Steam-ready port of the SpriteKit prototype. **This is the active project.**

## Playable slice (F5)

1. Open this `godot/` folder in **Godot 4.6** (4.7 is not required and is not a ship target)
2. Press **F5** → main menu
3. **Start — Diner** → Episode 1

Jada uses Pass 2 SpriteFrames from `assets/jada/pass2/` (idle 4-dir + walk SE/SW/NE/NW). Walking cycles frames on screen. Waiters patrol / approach, manager paces the counter, rival wanders. Camera frames the whole diner so booths, counter, and floor read (not tiny ants).

Outburst (Heat 100) swaps 1:1 broken furniture with smash SFX when the wav is on disk. Staff/rival/thief/security load `assets/npc/{role}_idle|walk_{dir}.png` when those 28 Desktop frames are present; otherwise `assets/npcs/` placeholders still move.

HUD is unchanged (HP, Heat, Clout, objectives, ● LIVE + RecDot, ViralTick, Held). FOCUS STOLEN and Flavor B racial spike stay deferred.

SFX / BGM load from `assets/sfx/` and `assets/music/` if those wavs are on disk (Desktop 16-bit mono 44.1 kHz: `bgm_venue_01_diner` + nine diner SFX). Missing files stay silent; Going Live still ducks BGM when a bed is playing.

Do not start episodes 2–10 from this slice.

## Requirements

- [Godot 4.6](https://godotengine.org/download/archive/4.6-stable/) Standard (not 4.7)
- macOS, Windows, or Linux

## Open & run

1. Install Godot **4.6**
2. **Import** → select this folder: `Outrage_Odyssey_Project/godot/`
3. Open `project.godot`
4. Press **F5** (or Play)

Main scene: `scenes/main_menu.tscn` → **Start — Diner**

## View

**Pass 2 kit:** 45° / 2:1 iso. Jada idle 4-dir + walk cycles (`jada_walk_se/sw_00..03` when present; in-repo `walk_se_00/01` + NE/NW 4-frame). Diner floors, walls, intact furniture, and broken outburst swaps (SE + flipped SW). NPC lock: `assets/npc/` with `assets/npcs/` placeholders (see `../ArtSource/NPC_SHEET_MAP.md`). Camera fits the whole playable diner.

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
