# Outrage Odyssey: new SNES-style soundtrack (review set, 2026-12-02)

**Start here:** `PREVIEW_MEDLEY.mp3` (2:33). Title 0:00 → Diner 0:35 → crossfade to LIVE with the Going-Live sting at 1:11 → Outburst 1:42 → Venue Dominated 2:11 → Bit Ended 2:16 → On Hold 2:21.
Then `OLD_vs_NEW_diner_20s.mp3`: 10 s of the current diner, then 10 s of the new one, loudness-matched.

| File (48 kHz/16-bit stereo WAV master) | Length | Loop |
|---|---|---|
| `bgm_title.wav`: Main Character Energy | 72.00 s | 384000 → 3456000 (intro 8 s) |
| `bgm_venue_01_diner.wav`: Petty Service | 87.27 s | whole file |
| `bgm_venue_01_diner_live.wav`: Petty Service (LIVE) | 87.27 s | whole file, same grid as the diner |
| `bgm_outburst.wav`: Main Character Meltdown | 29.09 s | whole file |
| `bgm_pause_on_hold.wav`: On Hold (optional) | 29.09 s | whole file |
| `sting_going_live.wav` | 2.79 s | one-shot |
| `sting_win_venue_dominated.wav` | 3.92 s | one-shot |
| `sting_lose_bit_ended.wav` | 4.51 s | one-shot |

- `ogg/`: Godot OGG Vorbis (q8) with `LOOPSTART`/`LOOPLENGTH` tags. `mp3/`: 320k previews. `godot_44k1/`: 44.1 kHz copies matching the repo's SOUND_CUES convention.
- `spectrograms/`: one PNG per track plus `ALL_TRACKS.png`. `LOUDNESS_TABLE.md`: loudness, peak, DC, seam and ARAM per file.
- `RESEARCH.md` (sources), `MUSIC_DESIGN.md` (leitmotif, adaptive plan, per-track spec, Godot notes), `REVISION_LOG.md`, `LICENSES.md`, and `src/` (renderer and editable scores).
- Nothing was committed to the repo. These are review files only.
