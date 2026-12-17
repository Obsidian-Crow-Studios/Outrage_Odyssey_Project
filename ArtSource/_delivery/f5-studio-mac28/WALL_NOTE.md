# mac28 WALL_NOTE — Ep1 diner walls (CLEANUP ONLY)

**Hold merge** for Supervisor QC + Jeremias confirm. No git commit/push.

## Brief
mac27 soft-progress: tips finally line up. mac28 is cleanup only:
1. Kill floating leftovers in grey void (env_corner orphans).
2. North tip: true in-corner / tip-up (no outward south wing).
3. East/west tips: remove extra panel past the join (overhang).
4. Keep south tip + mac25 bays + step-2 paint frozen.

## Exact deletions

### Code (`godot/scripts/diner_level.gd`)
| Deleted | Where | Why |
|---------|-------|-----|
| `_stamp_env(env, "env_corner_a", nw + Vector2(8.0, 4.0), 0.12)` | `_place_envelope_roof` | Floated as miniature corner in grey void above north tip |
| `_stamp_env(env, "env_corner_b", ne + Vector2(-8.0, 4.0), 0.12, true)` | `_place_envelope_roof` | Same — orphan past east/north void |

### Code reinforced (not deleted)
- Second `_hide_envelope_wall_sprites()` call **after** `_place_envelope_kit()` so no leftover `group("wall")` Sprite2D draws post-envelope.
- QC probes stay `visible=false` / parked at `-100000` (unchanged).

### Kept env stamps
- `env_hvac` (roof span top)
- `env_door_a` + `env_lantern_l` / `env_lantern_r` (south door)

### Art overhang pixels (east/west tip PNGs)
- Removed full `SW_R` half-bay past the join (~cols 40–63 of the old SE_L\|SW_R valley = south tip reused as east).
- East tip now = `SE_L` (abuts SE run) + 8px `SW_R` post strip only.
- Live capture: east rightmost wall x **747→666** (−81px); west leftmost **535→613** (+78px inward).

## Tip PNG changes

| File | mac27 MD5 | mac28 MD5 | Change |
|------|-----------|-----------|--------|
| `wall_corner_south.png` | `4befff86c81cdd6c1e941e133f3ea3dd` | **SAME (frozen)** | byte-identical |
| `wall_corner_out` / `outer` | = south | = south | frozen aliases |
| `wall_corner_east.png` | `4befff86…` (=south) | `c1857c025f07bf19b3620ec645a107af` | thin end-cap; stops at join |
| `wall_corner_west.png` | `a9929d90…` | `a2c2089e285a76e5b9feecfd751fe932` | **TRUE H-flip of new east** |
| `wall_corner_north.png` | `916a1ad9…` (SE_R\|SW_L valley) | `ef5d96832b07358fa3c8b1ad65c173dd` | **SW_L\|SE_R peak** tip-up / in-corner |
| `wall_corner_in` / `inner` | = north | = north | aliases follow north |

## Frozen (untouched)
- mac25 `wall_se.png` / `wall_sw.png` / door / window PNGs
- step-2 SE/SW paint in `_paint_wall_modules` (IDs 0–3 + tip cells 4–7 at `(12,10)/(12,-1)/(-1,10)/(-1,-1)`)
- south tip silhouette (mac27 lined-up valley)
- No TileMap rotate; no SEP7 UV; no continuous/span/volume

## Tip → cell map (unchanged paint)
| ID | Source PNG | Cell |
|----|------------|------|
| 4 | wall_corner_south | `(12, 10)` |
| 5 | wall_corner_east | `(12, -1)` |
| 6 | wall_corner_west | `(-1, 10)` |
| 7 | wall_corner_north | `(-1, -1)` |

## Self-QC
Grey void empty of env_corner orphans; north is tip-up peak (no south-valley wing); east/west join stops at tip (~80px overhang gone); south tip capture byte-identical to mac27; long runs still mac25 framed bays.

## Delivery
`ArtSource/_delivery/f5-studio-mac28/` — venue + tip closeups + tip cell PNGs + this note.
Box mirror: `/workspace/corner-qc/mac28/`.
