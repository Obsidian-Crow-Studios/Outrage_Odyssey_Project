# f5-studio-mac9 — full-face walls @ step 1.0

## Metrics
- Disk `wall_se`/`wall_sw`: 64×80, mid-face opaque cols **0–63 = 64px**, no gutters
- Runtime sealed `wall_se`: mid-face span 64 [0,63]; near-black face px = 0
- `WALL_STAMP_STEP := 1.0`, `WALL_NATIVE_SCALE := 1.0`
- Stamp gx north/south: integers 0..11; corners integer (-1,-1)/(12,-1)/(-1,10)/(12,10)
- Door once @ gx=6 south; windows once @ gx=3 and gx=9 north
- wall_count 50 (was 72 at fractional 42/64)
- Scale identity Vector2(1,1); fix_alpha_border=false unchanged
- Godot reimport of full-face PNGs done

## Visual QC
- North crop: continuous cream+green band; corner wrap aligns (Jeremias look)
- SW crop: face cream+green continuous; top cornice still reads as discrete iso module tops (expected silhouette, not densify 0.25 fins)

## Soft
- Pass2 Jada / opacity freeze untouched
- No densify / WALL_FIT
- Gospel: ArtSource/EP1_WALL_WIRING_GOSPEL.md (full-face → step 1.0)
- Pack note: ArtSource/EP1_FULLFACE_WALLS_NOTE.md · ep1-fullface-walls.tgz
