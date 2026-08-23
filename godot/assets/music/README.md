# BGM

Looping beds on Jeremias's Mac at `godot/assets/music/` (untracked locally; not generated here).

Path convention: `godot/assets/music/bgm_*.wav` (`AudioStream` loop = true).

Shipped hooks:

- `bgm_title.wav` — main menu
- `bgm_venue_01_diner.wav` — diner episode (`GameAudio.play_venue(1)`)
- `bgm_rival_midboss.wav` — `enter_rival()` replaces the venue bed; `exit_rival()` restores it
- `bgm_final_boss.wav` — `play_final_boss()` (ep10 bouncer; hooked, unused until that episode)
- `bgm_ending.wav` — `play_ending()` campaign / season wrap; diner Venue Dominated recap

Venues 2–10 use the same `bgm_*.wav` names when those episodes ship.
`GameAudio.play_bgm("bgm_title")` loads `res://assets/music/bgm_title.wav` if present.
Do not delete this folder.
