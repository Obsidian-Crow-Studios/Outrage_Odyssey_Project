# Episode 1 audio status

Godot **4.7.1** headless. No new audio files. No art changes. Cue names stay the locked ones in `SOUND_CUES.md`.

`GameAudio` is one guarded loader. It checks `ResourceLoader.exists`, then reads a wav that is actually on disk with `AudioStreamWAV.load_from_file`. It does **not** call `load()` on these paths. The `.import` sidecars point at `res://.godot/imported/*.sample`, that folder is gitignored, and `load()` prints `ERROR: Cannot open file` plus `Failed loading resource` on a cold checkout even when the wav is in git. That is what the headless captures were logging.

A path that is not on disk warns once (`GameAudio: missing <path> (no file; staying silent)`) and stays silent. Later plays of the same path do not warn again and do not error. Nothing is substituted for a missing cue. No filename in code was retargeted: every locked name already matched the file on disk, or the file is simply absent.

Bus layout: none. `project.godot` has no audio-bus section, so every player uses **Master** at **0 dB**. Going Live ducks the bed **−6 dB** for 2.4s, then eases back over 0.35s. Viral Heat and Outburst are one-shots on top of the venue bed. There is no Viral/Outburst music switch in code, so none was added.

## Cue map

| Path | Caller | Event | On disk | SOUND_CUES |
|------|--------|-------|---------|------------|
| `res://assets/music/bgm_title.wav` | `main_menu.gd` `_ready` `play_bgm` | Main menu | yes | `bgm_title` |
| `res://assets/music/bgm_venue_01_diner.wav` | `diner_level.gd` `_ready` `play_venue(1)` | Episode 1 venue bed | yes | `bgm_venue_01_diner` |
| `res://assets/sfx/sfx_interact_slight.wav` | `level_base.gd` `_show_dialogue` | Dialogue open / slight spotted | yes | `interact_slight` |
| `res://assets/sfx/sfx_interact_slight.wav` | `qc_capture.gd` `_audio_report` | QC proof that the cue starts | yes | `interact_slight` |
| `res://assets/sfx/sfx_heat_tick.wav` | `level_base.gd` heat setter `heat_tick` | Heat increases (retrigger-cut, one voice) | yes | `heat_tick` |
| `res://assets/sfx/sfx_viral_threshold.wav` | `level_base.gd` `_enter_viral_heat` | Heat crosses 60, once | yes | `viral_threshold` |
| `res://assets/sfx/sfx_going_live.wav` | `level_base.gd` `go_live` → `going_live` | Going Live stinger, ducks BGM −6 dB | yes | `going_live` |
| `res://assets/sfx/sfx_outburst_smash.wav` | `diner_level.gd` `_destroy_props` | Outburst furniture smash | yes | `outburst_smash` |
| `res://assets/sfx/sfx_outburst_smash.wav` | `diner_level.gd` `_try_player_smash` | Player smash (Heat ≥ 30 or Outburst) | yes | `outburst_smash` |
| `res://assets/sfx/sfx_steal_loot.wav` | `level_base.gd` `_collect` | Loot pickup | yes | `steal_loot` |
| `res://assets/sfx/sfx_thief.wav` | `level_base.gd` `_spawn_thieves` | Thief spawn (Ep1 `spawn_thieves` is off; the call is still there) | yes | `thief` |
| `res://assets/sfx/sfx_win_venue_dominated.wav` | `level_base.gd` `_win_level` | Venue Dominated | yes | `win_venue_dominated` |
| `res://assets/sfx/sfx_lose_bit_ended.wav` | `level_base.gd` `_game_over` | Bit Ended | yes | `lose_bit_ended` |
| `res://assets/music/bgm_ending.wav` | `level_base.gd` `_win_level` 1.05s later `play_ending` | After the win sting (PR #35 delay kept) | **no** | named in the music README, not a file in git |
| `res://assets/music/bgm_rival_midboss.wav` | `level_base.gd` `start_rival_focus` / `defeat_rival` | Rival bed, then restore the venue bed | **no** | music README |
| `res://assets/music/bgm_final_boss.wav` | `game_audio.gd` `play_final_boss` (no Episode 1 caller) | Ep10 bouncer | **no** | music README |
| `res://assets/music/bgm_venue_02_hotel.wav` | `game_audio.gd` `play_venue(2)` | Episode 2 | **no** | music README |
| `res://assets/music/bgm_venue_03_cruise.wav` | `game_audio.gd` `play_venue(3)` | Episode 3 | **no** | music README |
| `res://assets/music/bgm_venue_04_mall.wav` | `game_audio.gd` `play_venue(4)` | Episode 4 | **no** | music README |
| `res://assets/music/bgm_venue_05_coffee.wav` | `game_audio.gd` `play_venue(5)` | Episode 5 | **no** | music README |
| `res://assets/music/bgm_venue_06_airport.wav` | `game_audio.gd` `play_venue(6)` | Episode 6 | **no** | music README |
| `res://assets/music/bgm_venue_07_salon.wav` | `game_audio.gd` `play_venue(7)` | Episode 7 | **no** | music README |
| `res://assets/music/bgm_venue_08_rideshare.wav` | `game_audio.gd` `play_venue(8)` | Episode 8 | **no** | music README |
| `res://assets/music/bgm_venue_09_stadium.wav` | `game_audio.gd` `play_venue(9)` | Episode 9 | **no** | music README |
| `res://assets/music/bgm_venue_10_club.wav` | `game_audio.gd` `play_venue(10)` | Episode 10 | **no** | music README |

Paths are declared in `godot/scripts/game_audio.gd` (`SFX`, `VENUE_BEDS`, `EXTRA_BEDS`). Callers use cue ids and `play_venue` / `play_bgm`, not their own filenames.

When a missing bed is requested, the loader returns without changing the player or `venue_stem`. `venue_stem` is updated only after that bed is loaded and playing. The diner bed keeps playing. `play_venue(2)` twice warns once.

## Files on disk

`godot/assets/sfx/` — 9 wavs, all referenced:

- `sfx_interact_slight.wav`
- `sfx_heat_tick.wav`
- `sfx_viral_threshold.wav`
- `sfx_going_live.wav`
- `sfx_outburst_smash.wav`
- `sfx_steal_loot.wav`
- `sfx_thief.wav`
- `sfx_win_venue_dominated.wav`
- `sfx_lose_bit_ended.wav`

`godot/assets/music/` — 2 wavs, both referenced:

- `bgm_title.wav` (loop-proving placeholder, plays on the menu)
- `bgm_venue_01_diner.wav` (Episode 1 bed)

### Unused files

None. Every wav under `godot/assets/sfx/` and `godot/assets/music/` is wired to an event above.

### Missing files for Jeremias to commit from his Mac

These 12 beds are in `godot/assets/music/README.md` (the “14 beds”) and are not in git. Commit them under these exact names. Do not rename, and do not point the cue at a different sound.

- `godot/assets/music/bgm_venue_02_hotel.wav`
- `godot/assets/music/bgm_venue_03_cruise.wav`
- `godot/assets/music/bgm_venue_04_mall.wav`
- `godot/assets/music/bgm_venue_05_coffee.wav`
- `godot/assets/music/bgm_venue_06_airport.wav`
- `godot/assets/music/bgm_venue_07_salon.wav`
- `godot/assets/music/bgm_venue_08_rideshare.wav`
- `godot/assets/music/bgm_venue_09_stadium.wav`
- `godot/assets/music/bgm_venue_10_club.wav`
- `godot/assets/music/bgm_rival_midboss.wav`
- `godot/assets/music/bgm_final_boss.wav`
- `godot/assets/music/bgm_ending.wav`

The “shorts” in the docs are the 9 SFX one-shots. All 9 are already in git and play. No short file is missing.

`bgm_title.wav` is in git. It is still the placeholder described in `SOUND_CUES.md`, not a missing file.

### Moments with no cue

These fire in code and have no `SOUND_CUES` row and no `GameAudio` call. They are not broken hookups of an existing file.

- Main menu Start / Quit click
- Heat reset to 0 at the end of Outburst (heat went down, so `heat_tick` does not retrigger)
- HP / security hit (`_apply_security_hit`) — security is not spawned in Episode 1
- Thief recovery (`_recover_from_thief`) — thieves are not spawned in Episode 1
- Lawyer pickup — not spawned in Episode 1
- Live-chat clout drip
- Footsteps
- Clout flash

`bgm_ending` is the one Episode 1 moment that is supposed to make a sound and cannot yet: Venue Dominated plays `sfx_win_venue_dominated`, waits 1.05s, then asks for `bgm_ending`. Until that wav is committed, the diner bed keeps playing.

## Shutdown

`GameAudio.shutdown()` stops every voice and leaves the WAV in memory for one mix. `release_streams()` / `finish_shutdown()` then clear the player streams and the caches. `finish_shutdown()` waits 0.2s so AudioServer can finish its fade-out; quitting in the same call as `stop()` leaks `AudioStreamPlaybackWAV`. Players use stream playback, not the sample pool, because `stop()` does not free a sample voice.

That cleanup runs on `NOTIFICATION_WM_CLOSE_REQUEST`, `NOTIFICATION_PREDELETE`, `tree_exiting`, and `_exit_tree`. The window close and the Quit button go through `request_quit()`, which waits out the mix and then quits. Scene changes do not remove the autoload, so gameplay audio is not stopped. After shutdown, `play` / `play_bgm` do nothing. The 1.05s win-sting delay is unchanged.

`godot/tests/run_all.gd` calls `finish_shutdown()` before `quit()`.

## Headless

Godot 4.7.1. The CI cold probe is a **WAV sample-cache** test. It deletes only `godot/.godot/imported/*.sample` (`find … -name '*.sample' -delete`). Imported textures (`.ctex`) and the rest of that directory stay. The step fails if any `*.sample` file remains, if no `.ctex` file is left, or if the probe log contains any line matching `ERROR:`.

A checkout with no `.godot` directory cannot load the diner: Godot 4.7.1 will not parse `class_name` scripts until `godot/.godot/global_script_class_cache.cfg` exists, and the probe then never quits. CI runs `godot --headless --path godot --import --quit` once when that file is missing, then deletes only the `*.sample` files and runs:

```
OO_AUDIO_PROBE=1 godot --headless --path godot --audio-driver Dummy
```

Suite, same commands as CI:

```
godot --headless --path godot --import --quit
godot --headless --path godot -s res://tests/run_all.gd
```

The env probe is idle during a normal F5. It runs the menu, enters the diner, adds 12 Heat, sets Heat to 100, then calls `play_venue(2)` twice.

| | Audio `ERROR` lines | Notes |
|--|---------------------|--------|
| Before the guarded loader | **57** | missing `.sample` files plus `push_error` |
| Cold probe, `*.sample` removed, `.ctex` kept | **0** `ERROR:` lines | title and diner beds playing; 9/9 SFX loaded; one hotel warning; `venue_stem` stays `bgm_venue_01_diner` |
| Suite after `--import` | **0** errors | `RESULTS pass=34 fail=0` |

`test_audio_playback` plays all 9 SFX and both beds and checks a non-null 16-bit 44.1 kHz stream, length matching the PCM, loop off for SFX and loop forward for beds, `playing == true`, and Master. `test_audio_warn_once` requires exactly one hotel notice and the same diner stream still playing. `test_audio_shutdown` requires the bed to be playing, then cleared, and a later `play` must not start it again.

The suite log's only audio warnings are that one hotel notice and one `bgm_ending` notice when the 1.05s win delay calls `play_ending`. Both are optional later-episode beds. No `resources still in use` line and no `ObjectDB` / `AudioStreamPlaybackWAV` leak after `finish_shutdown()`.

`godot/assets/sfx/README.md` and `SOUND_CUES.md` match the loader: a missing cue warns once and stays silent.
