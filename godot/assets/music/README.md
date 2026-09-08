# BGM

Looping beds. Episode 1 F5 commits placeholder chirps for `bgm_title` and
`bgm_venue_01_diner` (see `SOUND_CUES.md`). Sound Engineer replaces in place.
Other venue beds remain Desktop-local until those episodes ship.

Path convention: `godot/assets/music/bgm_*.wav` (`AudioStream` loop = true).

Full set (14):

| Stem | When |
|------|------|
| `bgm_title` | Main menu (F5) |
| `bgm_venue_01_diner` | Episode 1 — `play_venue(1)` (F5 diner enter) |
| `bgm_venue_02_hotel` | Episode 2 — `play_venue(2)` |
| `bgm_venue_03_cruise` | Episode 3 — `play_venue(3)` |
| `bgm_venue_04_mall` | Episode 4 — `play_venue(4)` |
| `bgm_venue_05_coffee` | Episode 5 — `play_venue(5)` |
| `bgm_venue_06_airport` | Episode 6 — `play_venue(6)` |
| `bgm_venue_07_salon` | Episode 7 — `play_venue(7)` |
| `bgm_venue_08_rideshare` | Episode 8 — `play_venue(8)` |
| `bgm_venue_09_stadium` | Episode 9 — `play_venue(9)` |
| `bgm_venue_10_club` | Episode 10 — `play_venue(10)` |
| `bgm_rival_midboss` | Rival focus-steal; restore venue on defeat |
| `bgm_final_boss` | Ep10 bouncer (`play_final_boss`) |
| `bgm_ending` | Campaign wrap / diner Venue Dominated recap |

Only title + diner play in the current F5 slice. Other beds are cached and looked up by episode id.
Do not delete this folder.
