# NPC lock (Episode 1 diner)

Desktop drop: **28 frames** in this folder. Camera 2:1 diamond / 45°. SE-biased; SW may exist as unique frames (do not `flip_h` those).

| Role | Frames |
|------|--------|
| waiter | idle 4dir + walk f0 4dir |
| manager | idle 4dir |
| rival | idle 4dir + walk f0 4dir |
| thief | idle 4dir |
| security | idle 4dir |

Names:

```
{role}_idle_{se,sw,ne,nw}.png
{role}_walk_{se,sw,ne,nw}.png          # f0 only (waiter, rival)
```

Jada walks live next door: `godot/assets/jada/pass2/jada_walk_se_00..03.png` and `jada_walk_sw_00..03.png`.

If a dashed iso diamond survives in alpha (Desktop already cleaned `rival_idle_sw.png`), `IsoFrames.strip_guides` punches leftover foot-box blobs only. Do not block F5 if a file is missing — old `godot/assets/npcs/*.png` placeholders stay as fallback.
