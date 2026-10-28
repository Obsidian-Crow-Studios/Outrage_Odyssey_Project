# Jada wardrobe paths

Playback order lives in `godot/scripts/player.gd`. Changing which frame plays when, or how fast, does not mean opening these pictures again.

## 1. Source cut sheets — do not rewrite

Immutable contact sheets. Hand-cuts are taken from them. A timing or order fine-tune must not edit, re-export, or replace these files.

| Sheet | What it holds |
|-------|----------------|
| `ArtSource/Jada/jada-iso-pass1.png` | Phone-up idle and walks. Columns left to right: SE, SW, NW, NE. Row 0 idle. Walk rows 0–1 are the SE opposite feet. On NE and NW, walk rows 2–3 are the back-view opposite feet. |
| `ArtSource/Jada/jada-pass2-4dir.png` | No-phone idles (top: SE, NE, SW, NW) and the one SE right-foot walk (bottom column 0). Bottom column 1 is that same stride. |
| `ArtSource/Jada/jada-walk-ne-nw.png` | No-phone NE (top) and NW (bottom) strides. Frame 0 is the stride used at runtime. |
| `ArtSource/Jada/jada-8dir-idle-walk.png` | No-phone 8-direction idle and one mid-stride. Order: n, ne, e, se, s, sw, w, nw. |

## 2. Normal wardrobe — derived, arms down, no phone

Runtime frames only. Safe to leave alone when the only change is playback order.

| Use | Path |
|-----|------|
| Standing, 8 directions | `godot/assets/jada/pass2/jada_idle_{n,ne,e,se,s,sw,w,nw}.png` |
| SE walk plant and rest | `godot/assets/jada/walk/normal/se_0.png`, `se_1.png` |
| NE walk stride and rest | `godot/assets/jada/walk/normal/ne_0.png`, `ne_1.png` |
| NW walk stride and rest | `godot/assets/jada/walk/normal/nw_0.png`, `nw_1.png` |

SW walk and, while LIVE, SW standing are `flip_h` of SE. Normal standing SW is the drawn Pass 2 idle, arms down.

There is still no drawn no-phone left-foot plant. Normal walks play the one real stride, then the feet-together rest, then that stride again.

## 3. LIVE / viral wardrobe — derived, phone up

Used for idle and for walks while Going Live, viral heat, or Outburst.

| Use | Path |
|-----|------|
| SE walk plants (locked) | `godot/assets/jada/walk/se_0.png`, `se_1.png` |
| SE walk rest and SE standing | `godot/assets/jada/walk/se_2.png` (one file, both jobs) |
| NE walk plants and NE standing | `godot/assets/jada/walk/live/ne_0.png`, `ne_1.png`, standing `ne_2.png` |
| NW walk plants and NW standing | `godot/assets/jada/walk/live/nw_0.png`, `nw_1.png`, standing `nw_2.png` |

SW standing and SW walk mirror the SE phone set. N standing borrows the NE phone idle. E and S standing borrow the SE phone idle. W standing mirrors the SE phone idle. Pass1 has no separate phone-up idle for N, E, S, or W.

Do not replace `se_0.png`, `se_1.png`, or `se_2.png` to retune timing. Those bytes stay the locked cuts.
