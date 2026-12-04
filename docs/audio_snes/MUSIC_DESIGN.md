# Outrage Odyssey: music design (Episode 1 set)

All cues are original. They are rendered by the SNES-style engine in `src/`: 8 voices, 32 kHz, BRR, Gaussian interpolation and S-DSP echo. Delivery is 48 kHz/16-bit stereo. Loop points below are **sample frames at 48 kHz**. The WAVs also carry them in a RIFF `smpl` chunk, which Godot 4.7 reads (checked headless on 4.7.2: title `loop_begin=384000`).

## The leitmotif: "Main Character" motif

```
A minor (Diner):   A4  C5  E5. D5 | (16th rest) G5. E5        rhythm: 8  8  8.  16 | r16  8.  4
                   "da  da  DAA-da    ·  DAA    DAA"
```
- It is 6 notes and 1 bar, ending open on the 5th after the "main character" leap to the ♭7. It is stated **in the first second** of the Diner loop and by **0:02** in the Title.
- **Answer phrase** (bar 2): D E F# A · G E D. The Dorian F# over D9 gives it the cheeky lift.
- **Ding motif**: E6→A6, a rising 4th on an FM bell (phone notification / Going Live). **Stream-ended**: A5→E5, the same 4th falling (Lose sting).
- Where it appears: Title (transposed to B, over Gmaj7-A13), Diner and Live (A Dorian), Outburst (16th-note Phrygian version with stutters), Win (major mode, rising to A6), Lose (inverted and descending, then tape-stop), Going Live (first 3 notes plus the ding), Pause (slow vibes).

## Adaptive plan for Episode 1

The table below is the original composition plan (48 kHz draft). **The game does not follow two of those rows.** Authoritative behavior, as implemented:

- **Live layer** starts when `is_live` becomes true (`go_live` / `GameAudio.going_live`), including Escalate and Extreme below Heat 60. It is not gated on Heat ≥ 60. Clearing `is_live` while the level is still running crossfades back to the diner bed. Win and lose set `is_live` false and stop the bed instead of crossfading.
- **Outburst** switches on the **next bar** (4 beats, 132 BPM, about 1.818 s), not the next beat. When the 15 s mode ends, music returns on the next bar to the live layer if `is_live` is still set (Outburst forces Live, and Heat resetting to 0 does not clear it). Otherwise it returns to the diner bed.
- **Pause** is not played. Episode 1 has no pause menu.

| Game state | Cue | How to switch |
|---|---|---|
| Main menu | `bgm_title` | loop from 8.000 s (sample 384000) |
| Diner, Heat 0-59 | `bgm_venue_01_diner` | whole-file loop |
| Going Live (Escalate/Extreme) | `sting_going_live` (optional, over the existing `sfx_going_live`) | one-shot; the existing −6 dB duck still applies |
| Heat ≥ 60 (Viral) | `bgm_venue_01_diner_live` | **same length, tempo, key and bar grid** as the diner bed. Crossfade at the same playback position (1 bar = 1.818 s is ideal). Godot 4.7: put both in an `AudioStreamSynchronized` (checked to exist in 4.7.2) and fade `stream_1/volume` from −60 dB to 0 dB. |
| Heat 100: Outburst (15 s) | `bgm_outburst` | switch on the next beat (0.4545 s grid). The drop is on beat 1. 16 bars = 29.09 s, so a 15 s Outburst never reaches the loop point. Afterwards, return to the diner bed (Heat resets to 0). |
| Venue Dominated | `sting_win_venue_dominated` | one-shot (3.9 s), music stopped |
| Bit Ended | `sting_lose_bit_ended` | one-shot (4.5 s), music stopped |
| Pause | `bgm_pause_on_hold` | whole-file loop, 66 BPM (exactly half the diner tempo) |

## Per-track specification

Bar = 4 beats. "Loop" values are 48 kHz sample frames, end exclusive.

### `bgm_title.wav`: "Main Character Energy"
- **120 BPM**, D major with B-minor motif colour. City-pop disco: four-on-the-floor, slap octave bass, e-piano offbeat comps, glam pulse lead, brass, string pad, vocal chops.
- **Structure**: Intro 4 bars (0:00-0:08: ding + shutter → motif on bell → the fill bar) | **Loop** 32 bars (0:08-1:12): A hook (8) → B anthem chorus with pads and "ah" chops (8) → C notification breakdown with riser (8) → A' motif with brass harmony and fill (8).
- **Loop**: start **384000** (8.000 s), end **3456000** (72.000 s). Intro bar 4 is identical to loop bar 32, so the hand-off into the loop and the loop seam are the same musical moment.
- Target −14 LUFS integrated, ≤ −1 dBTP.
- Chords (loop): `Gmaj7 A13 Gmaj7 A13 Gmaj7 F#m7 Em9 F#7#9 | Gmaj7 A6 F#m7 Bm7 Em9 A13 Dmaj7 D7 | Gmaj7 Gmaj7 F#m7 F#m7 Em9 Em9 Asus4 A7 | (A again)`

### `bgm_venue_01_diner.wav`: "Petty Service" (normal bed)
- **132 BPM**, A Dorian, 48 bars = **87.273 s**. City-pop / boogie funk: slap bass, e-piano shell voicings (Kondo-style open guide tones), vibes lead, brass stabs and counter-melody, light backbeat, a camera-shutter accent, and the ding.
- **Structure**: A 0:00 (motif) → A' 0:14.5 (brass counter-melody) → B 0:29.1 ("complaint" theme, glam lead) → C 0:43.6 (breakdown: kick only, notification dings on bell, shutters, snare-roll build) → A'' 0:58.2 (motif plus brass in 6ths) → D 1:12.7 (climbing turnaround and tom fill back to the top).
- **Loop**: whole file, 0 → **4189092**.
- Target **−15 LUFS** (a bed under dialogue; it sits 1 LU under the Live layer on purpose), ≤ −1 dBTP.
- Chords: `A: Am9 D9 Am9 D9 Fmaj7 Em7 Dm7 E7#9 | B: Fmaj7 G6 Em7 Am9 Dm9 G13 Cmaj7 E7#9 | C: Fmaj7 Fmaj7 Em7 Em7 Dm9 Dm9 Esus4 E7 | D: Fmaj7 G6 Am9 Am9/G Fmaj7 G6 Bm7b5 E7#9` (order A A B C A D)

### `bgm_venue_01_diner_live.wav`: "Petty Service (LIVE)" (Viral intensity layer)
- The **same 48-bar grid, key and chords** as the normal bed. Changes: the glam pulse lead with vibrato replaces the vibes, plus 32nd **stutter edits** at phrase ends. Pitched **"ah" vocal chops** play in the Jersey call-and-response slots, with "hey!" shouts. **808 sub** follows the **Jersey 5-kick** (16th steps 1-5-9-12-15). Kick+clap sit in one layered sample (one voice). There are 16th hats with 32nd rolls, a **phonk cowbell** riff on chord tones (16ths), and a wetter echo.
- **Loop**: whole file, 0 → **4189092** (identical to the normal bed).
- Target −14 LUFS, ≤ −1 dBTP.

### `bgm_outburst.wav`: "Main Character Meltdown"
- **132 BPM**, A Phrygian (power roots A A B♭ G | A F E E | A A B♭ G | F G B♭ E). It's phonk and hardtekk energy on SNES samples: 808 slides, orchestra hits, cowbell riff, "hey" shouts, the motif in 16ths and stutters.
- **Structure**: bars 1-4 **drop on beat 1** (0:00) → 5-6 **beat switch** to half-time (0:07.3) → 7 Jersey bounce (0:10.9) → 8 stutter and riser build (0:12.7) → 9-12 drop II (0:14.5) → 13-15 climb → 16 build back to the top (0:27.3).
- **Loop**: whole file, 0 → **1396365** (29.091 s).
- Target −13 LUFS (the climax is allowed to be 1 LU hotter), ≤ −1 dBTP.

### `bgm_pause_on_hold.wav`: "On Hold" (optional)
- **66 BPM**, A Dorian lo-fi "hold music": slow vibes motif, e-piano, soft boom-bap, long echo (EDL 10 = 160 ms). There is one ding in the last bar, as if a notification arrives while you wait.
- **Loop**: whole file, 0 → **1396365** (29.091 s). Target −17 LUFS (menu level).

### Stingers (one-shots)
| File | Length | Content | Target |
|---|---|---|---|
| `sting_going_live.wav` | 2.79 s | ding → shutter double-click → first 3 notes of the motif → noise riser → orchestra hit and crash on beat 4 | −14 LUFS |
| `sting_win_venue_dominated.wav` | 3.92 s | ding and shutter, then the motif in **A major** with brass harmony, rising to A6, ending on an A6/9 chord with a crash | −14 LUFS |
| `sting_lose_bit_ended.wav` | 4.51 s | the motif **descending** (E D C A · G E), then Fm6 with a **tape-stop** pitch fall on every voice, then the "stream ended" falling 4th on the bell | −15 LUFS |

## Voice allocation (8 voices per cue)

| Voice | Diner | Diner LIVE | Title | Outburst |
|---|---|---|---|---|
| 1 | vibes / glam lead / bell (breakdown) | glam lead + stutters | glam lead / bell | glam lead (motif in 16ths) |
| 2 | brass stabs, counter-melody, 6ths, shutter | "ah"/"hey" vocal chops, shutter | brass / "ah" chops / shutter | "hey" / "ah" chops |
| 3-4 | e-piano shell voicings | e-piano (tighter gate) | e-piano / string pad | orchestra hit / phonk cowbell |
| 5 | slap bass | 808 sub (Jersey rhythm) | slap disco octaves | 808 sub with slides |
| 6 | kick/snare/tom (one voice) | Jersey kicks + layered kick-clap | four-on-floor (kick-clap layered on 2 & 4) | 808 kick, kick-clap, rolls |
| 7 | noise hats (shared noise clock) | noise hats, 32nd rolls | noise hats | noise hats |
| 8 | crash / ding / shutter | phonk cowbell | crash / ding / riser (hats rest while the riser runs, since there is one noise clock) | crash / riser / ding |

## Godot 4.7 integration notes (for whoever wires it in; the repo was not touched)
- The current `.import` for `bgm_venue_01_diner.wav` has `force/mono=true`. These masters are stereo (the echo uses an inverted right channel for width, a real SNES trick), so set `force/mono=false`.
- Title intro and loop with WAV: `edit/loop_mode=0` (Detect From WAV) reads the `smpl` chunk (loop_begin 384000). `GameAudio._load_loop()` keeps that because `loop_end > loop_begin`. With OGG: `loop=true`, `loop_offset=8.0`.
- OGG `bpm`/`beat_count`/`bar_beats` for beat-synced switching: title 120/144/4, diner and live 132/192/4, outburst 132/64/4, pause 66/32/4.
- The repo convention in `SOUND_CUES.md` is 44.1 kHz. Matching **44.1 kHz copies** are in `godot_44k1/` with loop points rescaled (title loop_begin 352800).
