# NPC lock (Episode 1 diner)

**Godot 4.7.** Camera 2:1 diamond / 45°. Shippable cast: **waiter + manager only**.

Pass 2 frames in this folder (from Art / `cursor/ep1-npc-pass2-assets`):

```
waiter_idle_{se,sw,ne,nw}.png
waiter_walk_{se,sw,ne,nw}_f0.png
manager_idle_{se,sw,ne,nw}.png
```

`IsoFrames` loads those names from `res://assets/npc/` only for waiter/manager.
**Do not** fall back to `assets/npcs/` blobs for the shippable cast. Placeholder
`waiter.png` / `manager.png` blobs are removed from `assets/npcs/`.

Rival / thief / security frames stay deferred (may still use `assets/npcs/` placeholders).
