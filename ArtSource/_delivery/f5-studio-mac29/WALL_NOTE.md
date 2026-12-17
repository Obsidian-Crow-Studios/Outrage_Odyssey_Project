# mac29 WALL_NOTE — Ep1 diner cleanup + E/W tip rebuild

Hold merge. No git commit/push.

- Deleted only the live `_stamp_env(env, "env_hvac", (nw + ne) * 0.5 + Vector2(36.0, -6.0), 0.55)` call: NE grey void is clear; no replacement roof unit.
- Rebuilt `wall_corner_east.png` as a one-sided valley end-cap with no wing/chevron/side flap; `wall_corner_west.png` is its true H-flip.

Frozen verified: south tip MD5 `4befff86c81cdd6c1e941e133f3ea3dd`; north tip + in/inner aliases; mac25 wall_se/wall_sw/door/window and step-2 paint; tip IDs 4–7; env_corner_a/b remain absent from live placement.
