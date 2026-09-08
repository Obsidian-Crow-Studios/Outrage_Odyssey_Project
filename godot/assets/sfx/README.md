# Diner SFX

Exact filenames on the **default bus** (no extra buses). `GameAudio` loads `res://assets/sfx/<file>`.
Episode 1 diner masters are **in git**. `GameAudio` errors if a diner cue fails to load — no silent no-op.

Sound Engineer diner audit — **16-bit 44.1 kHz** (SFX mono; diner BGM may be stereo):

- `sfx_interact_slight.wav` — ~95ms, more body, still sour slight
- `sfx_heat_tick.wav` — heat up (retrigger-cut, do not stack)
- `sfx_viral_threshold.wav` — once when Heat crosses 60
- `sfx_going_live.wav` — Going Live stinger (ducks BGM −6 dB)
- `sfx_outburst_smash.wav` — ~0.45s furniture crash
- `sfx_steal_loot.wav` — steal / loot pickup
- `sfx_thief.wav` — thief spawn
- `sfx_win_venue_dominated.wav` — Venue Dominated
- `sfx_lose_bit_ended.wav` — Bit Ended

See `SOUND_CUES.md`. Do not rename.
