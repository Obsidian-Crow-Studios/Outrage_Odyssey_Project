# Episode 1 diner — Sound cue filenames (locked)

Engine: **Godot 4.7**. `GameAudio` plays these exact paths on the **Master** bus (no extra bus layout). Music sits at **0 dB**. Going Live ducks the bed **−6 dB** for 2.4s, then eases back.
Format: **16-bit PCM, 44.1 kHz** (SFX mono; diner bed may be stereo). Do not rename.

One guarded loader checks `ResourceLoader.exists`, then reads the wav on disk. It does not call `load()` on these paths: a cold checkout has no `res://.godot/imported/*.sample`, and `load()` errors even when the wav is in git. A missing file warns **once** and stays silent. It does not error, and it does not warn again on later frames. Nothing is substituted for a missing cue.

Viral Heat and Outburst are one-shots over the venue bed. There is no separate Viral/Outburst music switch. Venue Dominated still waits 1.05s so the win sting can read before `bgm_ending` (that bed is not in git yet, so the diner bed keeps playing).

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

The other 12 beds (`bgm_venue_02_hotel` … `bgm_venue_10_club`, `bgm_rival_midboss`, `bgm_final_boss`, `bgm_ending`) are looked up by those names and are **not in git**. See `docs/AUDIO_STATUS.md` for the file list Jeremias still needs to commit. Do not point those cues at a different wav.
