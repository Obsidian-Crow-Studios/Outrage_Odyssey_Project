# Episode 1 diner — Sound cue filenames (locked)

Engine: **Godot 4.7**. `GameAudio` loads these exact paths on the default bus.
Format: **16-bit PCM mono, 44.1 kHz**. Do not rename.

Diner SFX + `bgm_venue_01_diner` are **masters in git** (merged from `cursor/ep1-audio-masters`).
`bgm_title` is still a loop-proving placeholder until a title master lands.

## SFX (`godot/assets/sfx/`)

| File | Cue id | When |
|------|--------|------|
| `sfx_interact_slight.wav` | `interact_slight` | Dialogue open / slight spotted (~95ms) |
| `sfx_heat_tick.wav` | `heat_tick` | Heat increases (retrigger-cut, do not stack) |
| `sfx_viral_threshold.wav` | `viral_threshold` | Heat crosses 60 (once) |
| `sfx_going_live.wav` | `going_live` | Going Live stinger (ducks BGM −6 dB) |
| `sfx_outburst_smash.wav` | `outburst_smash` | Furniture smash (~0.45s) |
| `sfx_steal_loot.wav` | `steal_loot` | Loot pickup |
| `sfx_thief.wav` | `thief` | Thief spawn (deferred cast; still wired) |
| `sfx_win_venue_dominated.wav` | `win_venue_dominated` | Venue Dominated |
| `sfx_lose_bit_ended.wav` | `lose_bit_ended` | Bit Ended |

## BGM (`godot/assets/music/`)

| File | When |
|------|------|
| `bgm_title.wav` | Main menu (placeholder until title master) |
| `bgm_venue_01_diner.wav` | Episode 1 via `GameAudio.play_venue(1)` (master) |
