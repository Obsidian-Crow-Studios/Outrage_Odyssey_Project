# Outrage Odyssey — Godot

Desktop / Steam-ready port of the SpriteKit prototype. **This is the active project.**

## Playable slice (F5)

1. Open this `godot/` folder in **Godot 4.7** (Desktop **4.7.1**; `project.godot` features = `4.7`)
2. Press **F5** → main menu
3. **Start — Diner** → Episode 1

Jada uses Pass 2 SpriteFrames from `assets/jada/pass2/` (idle 4-dir + walk SE/SW/NE/NW). Walking cycles frames on screen. Episode 1 cast is **Jada, bartender, register attendant, kitchen worker, and manager**. Staff load `assets/npc/` Pass2 frames (`waiter_walk_*_f0.png`); no `assets/npcs/` blob fallback for that cast. Venue camera stays locked on the diner (no inverted pan). The diner interior is walkable. The sidewalk and street are non-walkable backdrop.

Outburst at Heat **100** lasts **15s**. Jada is invulnerable. Smash swaps furniture to its broken version in place (art under `assets/tiles/diner/` and `assets/props/`). Heat resets to **0** afterward.

HUD shows HP **100**, Heat, Clout, objectives, ● LIVE + RecDot, ViralTick, and Held (max **3**). Viral Heat is **60**. Neutral is **+10** Heat (no Live). Escalate is **+25** (Going Live). Extreme is **+40** (Going Live). Win goals: **3** escalations, **$100** stolen, **1** Outburst, **0** recoveries. **Later episodes** (not spawned here): FOCUS STOLEN, Flavor B, rival, thief, security, Call Lawyer.

SFX / BGM load from `assets/sfx/` and `assets/music/` (diner masters in git; see `../SOUND_CUES.md`). Going Live ducks BGM.

Do not start episodes 2–10 from this slice.

## Requirements

- [Godot 4.7.1](https://godotengine.org/download/archive/4.7.1-stable/) Standard (`project.godot` tagged **4.7**)
- macOS, Windows, or Linux

## Open & run

1. Install Godot **4.7** (Desktop **4.7.1**)
2. **Import** → select this folder: `Outrage_Odyssey_Project/godot/`
3. Open `project.godot`
4. Press **F5** (or Play)

Main scene: `scenes/main_menu.tscn` → **Start — Diner**

## View

**Environments:** 2:1 dimetric TileSets (64×32 Diamond Down). Jada idle 4-dir + walk cycles (`jada_walk_se/sw_00..03` when present; in-repo `walk_se_00/01` + NE/NW 4-frame). Diner floors, walls, intact furniture, and broken outburst swaps (SE + flipped SW). NPC lock: `assets/npc/` with `assets/npcs/` placeholders (see `../ArtSource/NPC_SHEET_MAP.md`). Camera fits the diner. Interior is walkable; sidewalk and street are non-walkable backdrop.

SFX one-shots: local files at `assets/sfx/sfx_*.wav` (see `assets/sfx/README.md`). `GameAudio` plays them if present.

BGM loops: `assets/music/bgm_*.wav` — title + diner play on F5; `play_venue(1…10)` looks up the rest. Rival / final boss / ending are hooked. Going Live ducks BGM −6 dB.

## Controls

| Action | Input |
|--------|--------|
| Move | **WASD** or arrows, or **click** ground |
| Interact / steal | **E** / **Space**, or **click** NPC / loot |
| Smash furniture | **F** / **J** (Heat or Outburst, near a prop) |
| Dialogue | Click a choice button |

## What's in Episode 1

Locked card: `scripts/ep1_diner_card.gd`.

- Clout, Heat → Viral Heat at **60**, Going Live, Outburst
- Dialogue: Neutral **+10** (no Live), Escalate **+25** (Going Live), Extreme **+40** (Going Live)
- Steal, held loot max **3**, goal **$100**
- Outburst at **100**: **15s**, invulnerable, furniture swaps to its broken version in place, Heat resets to **0**
- Goals: **3** escalations, **$100** stolen, **1** Outburst, **0** recoveries. HP **100**. “Venue Dominated” / “Bit Ended”
- Jada idle 4-dir + walk from the approved dimetric sheets (portraits unused in-world)

**Later episodes** (not this slice): thieves and recover-drop, Call Lawyer, rival, FOCUS STOLEN, Flavor B, security.

## Layout

```
godot/
  project.godot
  scenes/           # menus, diner, entities
  scripts/          # GDScript gameplay
  assets/jada/      # Jada frames (old portraits are TEMP)
  assets/tiles/     # 2:1 dimetric tiles (64×32 Diamond Down)
```

## Legacy iOS

The Xcode / SpriteKit app under `../Outrage_Odyssey_Project/` is the old prototype. Prefer this Godot folder for all new work.

## Steam (later)

1. Finish gameplay in Godot  
2. **Project → Export** → Windows Desktop  
3. Create Steamworks app → upload build  

## Art / Aseprite

Keep dropping frames in `../ArtSource/Jada/export/` — then copy into `assets/jada/` (or ask the agent to wire new anims).
