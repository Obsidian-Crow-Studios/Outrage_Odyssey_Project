# BGM

Looping beds on Jeremias's Mac at `godot/assets/music/` (untracked locally; not generated here).

Path convention: `godot/assets/music/bgm_*.wav` (`AudioStream` loop = true).

Shipped hooks (F5 slice):

- `bgm_title.wav` — main menu
- `bgm_venue_01_diner.wav` — diner episode

More venue / boss / ending beds use the same `bgm_*.wav` names. `GameAudio.play_bgm("bgm_title")` loads `res://assets/music/bgm_title.wav` if present.
Do not delete this folder.
