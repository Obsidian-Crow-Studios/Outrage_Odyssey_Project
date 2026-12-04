# Episode 1 diner — Sound cue filenames (locked)

Engine: **Godot 4.7**. `GameAudio` plays these paths on the **Master** bus (no extra bus layout). Music sits at **0 dB**. Going Live still ducks the bed **−6 dB** for 2.4s, then eases back over 0.35s, and the Going Live stinger plays on top.

Format: **16-bit PCM, 44.1 kHz**. Music is **stereo**. The three stingers below are **stereo**. The other SFX are **mono**. Do not rename, re-encode, trim, or normalize the masters. Loop points live in the WAV `smpl` chunk; the loader keeps them.

One guarded loader checks `ResourceLoader.exists`, then reads the wav on disk with `AudioStreamWAV.load_from_file`. It does not call `load()` on these paths. A missing file warns **once** and stays silent.

## Adaptive bed (132 BPM, bar = 4 beats ≈ 1.818 s)

`bgm_venue_01_diner` and `bgm_venue_01_diner_live` are the same length and bar grid. The diner WAV stays on the music player. The live WAV is a second player started at the same playback position. Going Live crossfades those volumes over **0.5 s** (0 dB ↔ −60 dB) and seeks the live player back onto the diner head if they drift. Clearing Live crossfades back the same way. Outburst replaces the diner WAV with `bgm_outburst` on the **next bar line**, then returns to the live layer if Jada is still Live, otherwise the diner bed, on the next bar of the same clock. A 15 s Outburst does not reach the outburst loop. `docs/audio_snes/MUSIC_DESIGN.md` is the composition spec. The hookup in this file and in `docs/AUDIO_STATUS.md` is what the game does.

Venue Dominated and Bit Ended play their stingers with the **bed stopped**. `bgm_ending` is still not in git; the existing 1.05 s `play_ending` request stays silent and warns once until that wav exists.

There is **no pause menu** in Episode 1, so `bgm_pause_on_hold` is not played.

## SFX (`godot/assets/sfx/`)

| File | Cue id | When |
|------|--------|------|
| `sfx_interact_slight.wav` | `interact_slight` | Dialogue open / slight spotted (~95ms) |
| `sfx_heat_tick.wav` | `heat_tick` | Heat increases (retrigger-cut, do not stack) |
| `sfx_viral_threshold.wav` | `viral_threshold` | Heat crosses 60 (once) |
| `sfx_going_live.wav` | `going_live` | Going Live stinger (ducks BGM −6 dB). New stereo master, same cue id |
| `sfx_outburst_smash.wav` | `outburst_smash` | Furniture smash (~0.45s) |
| `sfx_steal_loot.wav` | `steal_loot` | Loot pickup |
| `sfx_thief.wav` | `thief` | Thief spawn (deferred cast; still wired) |
| `sfx_win_venue_dominated.wav` | `win_venue_dominated` | Venue Dominated. Bed stops. New stereo master, same cue id |
| `sfx_lose_bit_ended.wav` | `lose_bit_ended` | Bit Ended. Bed stops. New stereo master, same cue id |

## BGM (`godot/assets/music/`)

| File | When |
|------|------|
| `bgm_title.wav` | Main menu. Loop 352800 → 3175199 (intro 8 s, then the 72 s file loops) |
| `bgm_venue_01_diner.wav` | Episode 1 bed via `GameAudio.play_venue(1)`. Whole-file loop, 87.27 s |
| `bgm_venue_01_diner_live.wav` | Live layer. Same grid as the diner bed. Crossfade on `is_live` |
| `bgm_outburst.wav` | Outburst, on the next 132 BPM bar. Whole-file loop, 29.09 s |
| `bgm_pause_on_hold.wav` | On disk (66 BPM). Not wired — no pause menu |

The other 12 beds (`bgm_venue_02_hotel` … `bgm_venue_10_club`, `bgm_rival_midboss`, `bgm_final_boss`, `bgm_ending`) are looked up by those names and are **not in git**. See `docs/AUDIO_STATUS.md`. Do not point those cues at a different wav.

Design notes for the masters: `docs/audio_snes/MUSIC_DESIGN.md`.
