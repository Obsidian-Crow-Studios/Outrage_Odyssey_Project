# TEMP — Jada frames

**Pass 2 is the lock:** diamond footprint, 45° / 2:1 iso, facings **SW / SE / NE / NW**.
**Pass 1** is a milder 3/4. The old `Jada_*.png` portraits in this folder are Pass 1
stand-ins so the diner still runs. They are **not** final art and must not be
imported as the ship look.

`player.gd` loads Pass 2 filenames first, then falls back to these portraits:

| Hook | Incoming Pass 2 sheet | TEMP stand-in now |
|------|----------------------|-------------------|
| idle SW/SE/NE/NW | `idle_sw.png` `idle_se.png` `idle_ne.png` `idle_nw.png` | `Jada_idle_handsHips.png` |
| walk 4-dir | `walk_{sw,se,ne,nw}_0.png` … `_3.png` | idle / portrait |
| point / angry / live / glam / hurt | `pose_*.png` | old `Jada_*.png` portraits |

Do **not** slice Pass 1 sheets (`jada-sheet.jpg`, flat S/E/W/N, south-only walk)
into these filenames as final art.

Wait for a new full 4-dir sheet in Pass 2 language: same body volume, diamond
under each sprite, SW/SE/NE/NW.
