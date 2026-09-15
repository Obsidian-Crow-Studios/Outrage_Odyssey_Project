# EP1 Sprite Sheet Spec — Plate Match / Clean Cuts

**Audience:** Art Director (Obsidian Crow)  
**Engine:** Godot 4.7.1 · Pass 2 camera lock  
**Date:** 2026-09-15  
**Branch:** `studio/ep1-plate-match`  
**Style lock:** Do **not** restyle or recolor Jada / diner gospel look. This brief is **re-cut / re-slice / alpha clean only**.

---

## 1. Iso grid (locked)

| Token | Pixels | Notes |
|-------|--------|-------|
| Floor diamond (cell) | **64×32** | 2:1 dimetric · `IsoHelper.TILE_W/H` · TileSet Diamond Down |
| Wall canvas (1 cell) | **64×80** | 48px vertical rise + 32px floor diamond at feet |
| Projection | **2:1 @ 26.565°** | Integer 2px horizontal : 1px vertical stairs. Not 30° “true iso”. |
| Footprint colliders | 64×32 diamond | Walls/props occupy the same ground diamond as floors |

**Power-of-two:** optional, **not required**. Prefer exact module sizes above.

---

## 2. Clean-cut rules (all sprites)

1. **RGBA PNG only** — no RGB matte sheets. Masters currently at `1280×720` RGB (`jada-8dir-idle-walk.png`, waiter/manager 8dir, smash) **must be re-exported with real alpha**.
2. **No black matte fringe** — transparent pixels must be `(0,0,0,0)` or chroma leftover cleared. Dark RGB left in `a=0` reads as floating black speckles under any filter.
3. **No opaque black end-caps** on wall side columns (engine `_seal_wall_texture` already tries to patch this; Art should deliver clean joins).
4. **Transparent padding** — keep a **uniform canvas** per animation set; do **not** trim each frame to a unique bbox (causes foot jitter). Prefer 2px empty pad inside the cell, feet on a shared baseline.
5. **No magenta / green screen left opaque** — punch to alpha; do not leave guide diamonds or crop dashes in the foot box.
6. **Nearest-neighbor** pipeline in Godot (`default_texture_filter=0`, `fix_alpha_border=true`, lossless, no mipmaps). Import cannot invent missing pixels or fix wrong aspect.

---

## 3. Walls (PRIORITY — wrong aspect today)

### Measured floor gospel
`godot/assets/tiles/diner/floor_*.png` → **64×32** ✓

### Current wall slices (DIRTY + WRONG SIZE)
Gospel bounce replacements under `godot/assets/tiles/diner/`:

| File | Current px | Issue |
|------|------------|-------|
| `wall_se.png` | 194×273 | Not 64×80; dark RGB in transparent; black edge caps |
| `wall_sw.png` | 172×266 | same |
| `wall_window(_se).png` | 182×275 | same |
| `wall_door(_se).png` | 178×265 | same |
| `wall_corner(_in/inner).png` | 220×234 | same |
| `wall_corner_out(er).png` | 131×215 | same + opaque black edge |

Engine currently **scales** these (`WALL_FIT_PX=96`, `WALL_SCALE_X/Y`) — resize alone **cannot** restore correct iso side angles or diamond feet. **Must re-cut.**

### Required deliverables (walls)

Re-slice from cream+green gospel sheet (`ArtSource/tilesets/diner-iso-walls-floors.png` or a clean redraw of the **same** look) into:

| Name | Cell | Facing | Notes |
|------|------|--------|-------|
| `wall_sw.png` | **64×80** | SW face | Diamond feet flush with floor 64×32 |
| `wall_se.png` | **64×80** | SE face | |
| `wall_corner_in.png` | **64×80** | Interior corner | Alias OK: `wall_corner.png` / `wall_corner_inner.png` |
| `wall_corner_out.png` | **64×80** | Outer corner | Alias OK: `wall_corner_outer.png` |
| `wall_door_se.png` | **64×80** | SE door | Alias: `wall_door.png`, `door_se.png` |
| `wall_window_se.png` | **64×80** | SE window | Alias: `wall_window.png`, `window_se.png` |

**Master sheet layout (preferred):** row of 6 cells, each **64×80**, **8px** gutter (matches `tools/build_diner_iso_tiles.py`).  
**SW twins:** Art may ship SE-only; engine can `flip_h` — but if SW is painted, keep identical 64×80 canvas.

**Drop path:** `godot/assets/tiles/diner/` (replace current oversized gospel slices).

---

## 4. Characters / NPCs

### Locked gameplay cells (Pass 2 wire — KEEP)

| Set | Cell | Source | Status |
|-----|------|--------|--------|
| Jada idle 4-dir + walk cycles from pass2 sheets | **48×64** | `jada-pass2-4dir.png` / `jada-walk-ne-nw.png` → `godot/assets/jada/pass2/idle_*.png`, `walk_*` | **Clean enough — leave alone** (uniform 48×64) |
| Placeholder NPCs | **48×64** | `godot/assets/npcs/*.png` | Leave alone |

### 8-dir bounce frames (NEED UNIFORM RE-CUT)

Variable canvases + some edge black. Engine `IsoFrames.fit_to_jada_height(…, 64)` can scale height, but **cannot** fix inconsistent aspect / foot baseline / fringe.

| Set | Current | Required uniform cell | Naming |
|-----|---------|----------------------|--------|
| Jada 8-dir idle | ~75–95 × 190–224 | **96×224** (or **48×64** if downscaled intentionally) | `jada_idle_{n,ne,e,se,s,sw,w,nw}.png` |
| Jada 8-dir walk f0 | ~75–108 × 194–228 | **same cell as idle** | `jada_walk_{dir}_f0.png` |
| Jada smash SE 00–04 | ~207–252 × 267–275 | **256×288** shared canvas | `jada_smash_se_00.png` … `_04.png` |
| Waiter idle+walk f0 | ~114–129 × 221–239 | **128×240** | `waiter_idle_{dir}.png`, `waiter_walk_{dir}_f0.png` |
| Manager idle+walk f0 | ~94–120 × 226–244 | **128×240** | `manager_idle_{dir}.png`, `manager_walk_{dir}_f0.png` |

**Feet:** bottom-center of cell, shared Y baseline across all dirs in a set.  
**Pad:** ≥2px transparent margin; no trim-to-content.  
**Masters:** re-export `ArtSource/Jada/jada-8dir-idle-walk.png`, `ArtSource/npc/waiter-8dir-idle-walk.png`, `ArtSource/npc/manager-8dir-idle-walk.png`, `ArtSource/actions/jada-smash-kick-se.png` as **RGBA** with punched alpha (no RGB matte).

**Drop paths:**  
- Jada → `godot/assets/jada/pass2/`  
- Staff → `godot/assets/npc/`  
- Smash → `godot/assets/jada/pass2/` (+ mirror `actions/` if used)

### Leave alone (portraits / alt poses)
Root `godot/assets/jada/Jada*.png` portraits — **not** in-world gameplay. Do not restyle. Optional alpha clean only if reused in UI.

---

## 5. What Godot can / cannot fix

| Issue | Import / engine | Needs Art re-cut |
|-------|-----------------|------------------|
| Dark halo under linear filter | `fix_alpha_border=true`, nearest filter | — |
| Soft blur / mip shimmer | no mipmaps, lossless, nearest | — |
| Dark RGB leftover in `a=0` (walls) | import helps fringe **display**; pixels remain dirty | **Yes — clear alpha** |
| Opaque black wall end-caps | runtime `_seal_wall_texture` band-aid | **Yes — paint clean joins** |
| Wall 194×273 vs floor 64×32 | scale distorts iso angle | **Yes — 64×80 cells** |
| Per-frame trimmed character sizes | height-fit only | **Yes — uniform canvas** |
| RGB master sheets | cannot invent alpha | **Yes — RGBA export** |
| Style / palette / silhouette | — | **Locked — do not redesign** |

---

## 6. Naming + deliverable checklist

```
godot/assets/tiles/diner/
  wall_se.png wall_sw.png
  wall_corner_in.png wall_corner_out.png
  wall_door_se.png wall_window_se.png
  (aliases optional: wall_corner.png, wall_door.png, wall_window.png, door_se.png, window_se.png)

godot/assets/jada/pass2/
  jada_idle_{n,ne,e,se,s,sw,w,nw}.png
  jada_walk_{dir}_f0.png
  jada_smash_se_00..04.png
  idle_{se,ne,sw,nw}.png          # keep existing 48×64 Pass2 wire

godot/assets/npc/
  waiter_idle_{dir}.png  waiter_walk_{dir}_f0.png
  manager_idle_{dir}.png manager_walk_{dir}_f0.png
```

Dirs: `n ne e se s sw w nw` (lowercase).

---

## 7. Art Director — short note

**Walls first.** Floor grid is correct at 64×32; current gospel wall PNGs are ~3× oversized with black fringe/end-caps. Re-cut every wall face to **64×80** matching the diamond feet — same cream/green look, no redesign.  

**Characters second.** Keep locked **48×64** Pass2 Jada wire. Re-cell the 8-dir bounce + smash + waiter/manager onto **uniform canvases** with punched alpha (masters must be RGBA).  

**Do not** regenerate Jada style, recolor, or Imagine-reroll. Cleaning fringe / consistent crop only.  

Engine import already set to nearest + `fix_alpha_border` + lossless for these paths; Art still owns correct pixels and aspect.
