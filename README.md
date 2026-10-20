# Outrage Odyssey

Satirical glam-influencer chaos game. **Active engine: Godot 4.7** (Desktop **4.7.1**).

## Open the game

1. Install [Godot 4.7](https://godotengine.org/download/archive/4.7.1-stable/) (Desktop ships **4.7.1**)
2. Open the **`godot/`** folder (`project.godot`)
3. Press **F5**

See [`godot/README.md`](godot/README.md) for how to open the project. Episode 1 rules in this file and in [`GAME_DESIGN.md`](GAME_DESIGN.md) match the locked card.

## Episode 1 (locked)

Source of truth: [`godot/scripts/ep1_diner_card.gd`](godot/scripts/ep1_diner_card.gd).  
Storyboard: [`ArtSource/storyboard/EPISODE_01_DINER.md`](ArtSource/storyboard/EPISODE_01_DINER.md).

| Rule | Value |
|------|--------|
| Neutral | **+10** Heat (no Live) |
| Escalate | **+25** Heat (Going Live) |
| Extreme | **+40** Heat (Going Live) |
| Viral Heat | **60** |
| Outburst | **100** — **15s**, invulnerable, smash swaps furniture to its broken version in place, Heat resets to **0** |
| Held loot | max **3** |
| HP | **100** |
| Win | **3** escalations, **$100** stolen, **1** Outburst, **0** recoveries → “Venue Dominated” |
| Lose | HP **0** → “Bit Ended” |
| Cast | Jada, bartender, register attendant, kitchen worker, manager |
| Walk | Diner **interior** is walkable. **Sidewalk and street** are non-walkable backdrop |
| Tiles | **2:1 dimetric** TileSets (**64×32 Diamond Down**) |

**Later episodes** (not in Episode 1): FOCUS STOLEN, Flavor B, rival, thief, security, Call Lawyer.

The campaign is still **10 venues** (diner through club boss). See [`GAME_DESIGN.md`](GAME_DESIGN.md).

## Repo layout

| Path | Purpose |
|------|---------|
| `godot/` | Game project (scenes, scripts, assets) |
| `godot/scripts/ep1_diner_card.gd` | Locked Episode 1 interaction card |
| `ArtSource/` | Aseprite export drop zone / source art |
| `ArtSource/storyboard/EPISODE_01_DINER.md` | Episode 1 storyboard |
| `GAME_DESIGN.md` | Design one-pager |

The old iOS / Swift / SpriteKit prototype has been removed.
