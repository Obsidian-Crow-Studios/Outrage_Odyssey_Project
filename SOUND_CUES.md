# Episode 1 diner — Sound cue filenames (locked)

Wav binaries were **never in git** (see `DIAGNOSIS.md`). Episode 1 F5 ships
**placeholder chirps** at these exact paths so slight → Heat → Live → Outburst
is audible. Sound Engineer replaces **in place** — do not rename.

Format: **16-bit PCM mono, 44.1 kHz**. `GameAudio` loads these on the default bus.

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

## BGM (`godot/assets/music/`) — F5 diner needs these two

| File | When |
|------|------|
| `bgm_title.wav` | Main menu |
| `bgm_venue_01_diner.wav` | Episode 1 via `GameAudio.play_venue(1)` |

Later beds (not required to enter the diner): `bgm_venue_02_hotel` … `bgm_venue_10_club`,
`bgm_rival_midboss`, `bgm_final_boss`, `bgm_ending`.

Regenerate placeholders: `python3 tools/make_loop_chirps.py`
