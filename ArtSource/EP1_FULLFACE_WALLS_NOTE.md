# Ep1 full-face walls (soft bounce) — 2026-09-15

## Ask
SE/SW mid-face was ~45px opaque with transparent gutters — wouldn't match Jeremias corner look at WALL_STAMP_STEP 1.0.

## Delivered
`wall_se` / `wall_sw` / `wall_door_se` / `wall_window_se` (+ aliases): **64×80**, **full 64px opaque** cream+green mid-face, diamond feet flush, no transparent side gutters, no near-black vertical grooves/cornice columns.
Corners kept from prior soft bounce (already full-opaque).

Drop: `godot/assets/tiles/diner/`
Pass2 / floors: leave alone.
Supervisor: set WALL_STAMP_STEP back to 1.0 and recapture.
