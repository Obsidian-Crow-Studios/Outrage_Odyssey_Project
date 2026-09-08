#!/usr/bin/env python3
"""Pass 2 iso waiter + manager frames for the shippable Ep1 cast.

Writes locked names into godot/assets/npc/ (NOT assets/npcs/ blobs):
  waiter_idle_{se,sw,ne,nw}.png  waiter_walk_{se,sw,ne,nw}.png
  manager_idle_{se,sw,ne,nw}.png manager_walk_{se,sw,ne,nw}.png (f0 for patrol)

No ArtSource NPC sheet exists in git; this matches diner palette + 48x64 iso.
"""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import slice_jada_iso as S  # noqa: E402

OUT = Path(__file__).resolve().parents[1] / "godot" / "assets" / "npc"
W, H = 48, 64
CLEAR = (0, 0, 0, 0)
INK = (18, 14, 16, 255)
SKIN = (196, 148, 108, 255)
SKIN_DK = (160, 112, 80, 255)
WHITE = (236, 228, 216, 255)
GREEN = (40, 84, 58, 255)
GREEN_LT = (58, 112, 74, 255)
PURPLE = (92, 58, 124, 255)
PURPLE_LT = (128, 84, 160, 255)
GREY = (52, 50, 58, 255)
GOLD = (212, 168, 52, 255)
HAIR = (36, 28, 30, 255)
SHOE = (24, 22, 26, 255)

DIRS = ("se", "sw", "ne", "nw")


def canvas():
    return [[CLEAR] * W for _ in range(H)]


def put(img, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        img[y][x] = c


def fill_ellipse(img, cx, cy, rx, ry, c):
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            if rx and ry and ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.05:
                put(img, x, y, c)


def outline(img):
    copy = [row[:] for row in img]
    for y in range(H):
        for x in range(W):
            if copy[y][x][3] == 0:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < W and 0 <= ny < H and copy[ny][nx][3] == 0:
                    put(img, nx, ny, INK)


def flip_h(img):
    return [list(reversed(row)) for row in img]


def shift(img, dx, dy):
    out = canvas()
    for y in range(H):
        for x in range(W):
            if img[y][x][3]:
                put(out, x + dx, y + dy, img[y][x])
    return out


def paint_body(img, facing: str, shirt, pants, apron=None, badge=False, walk=0):
    """Iso 3/4. SE/NE lean right; SW/NW lean left. Walk 0/1 swaps stride."""
    front = facing in ("se", "sw")
    rightish = facing in ("se", "ne")
    cx = 26 if rightish else 22
    head_y = 16 if front else 15
    fill_ellipse(img, cx, head_y, 7, 8, SKIN)
    hair_y = 12 if front else 11
    fill_ellipse(img, cx - (1 if rightish else -1), hair_y, 8, 5, HAIR)
    if apron:
        # Waiter paper visor
        for x in range(cx - 6, cx + 7):
            put(img, x, head_y - 7, WHITE)
        fill_ellipse(img, cx, head_y - 8, 6, 3, WHITE)
    if front:
        put(img, cx - 3, head_y + 1, INK)
        put(img, cx - 2, head_y + 1, INK)
        put(img, cx + 2, head_y + 1, INK)
        put(img, cx + 3, head_y + 1, INK)
    torso_top, torso_bot = 24, 42
    for y in range(torso_top, torso_bot):
        t = (y - torso_top) / 18.0
        half = int(10 - t * 2)
        for x in range(cx - half, cx + half + 1):
            c = shirt
            if apron and y >= 28 and abs(x - cx) < 6:
                c = apron
            put(img, x, y, c)
    arm_l = cx - 11
    arm_r = cx + 10
    for y in range(26, 40):
        put(img, arm_l, y, shirt)
        put(img, arm_l + 1, y, shirt)
        put(img, arm_r, y, shirt)
        put(img, arm_r + 1, y, shirt)
    fill_ellipse(img, arm_l, 40, 2, 2, SKIN_DK)
    fill_ellipse(img, arm_r + 1, 40, 2, 2, SKIN)
    if badge:
        put(img, cx + 2, 31, GOLD)
        put(img, cx + 3, 31, GOLD)
        put(img, cx + 2, 32, GOLD)
    # Legs / stride
    ly = 42
    stride = 2 if walk else 0
    if walk == 1:
        stride = -2
    left_x = cx - 5 + (-stride if front else stride)
    right_x = cx + 3 + (stride if front else -stride)
    for y in range(ly, 56):
        put(img, left_x, y, pants)
        put(img, left_x + 1, y, pants)
        put(img, left_x + 2, y, pants)
        put(img, left_x + 3, y, pants)
        put(img, right_x, y, pants)
        put(img, right_x + 1, y, pants)
        put(img, right_x + 2, y, pants)
        put(img, right_x + 3, y, pants)
    for x in range(left_x - 1, left_x + 4):
        put(img, x, 56, SHOE)
        put(img, x, 57, SHOE)
    for x in range(right_x - 1, right_x + 4):
        put(img, x, 56, SHOE)
        put(img, x, 57, SHOE)
    if apron:
        for y in range(24, 30):
            put(img, cx - 2, y, GREEN_LT)
    if front:
        put(img, cx - 3, head_y + 2, INK)
        put(img, cx - 2, head_y + 2, INK)
        put(img, cx + 2, head_y + 2, INK)
        put(img, cx + 3, head_y + 2, INK)
        put(img, cx, head_y + 4, SKIN_DK)
        put(img, cx, head_y + 6, INK)


def waiter(facing: str, walk: int = 0):
    img = canvas()
    paint_body(img, facing, WHITE, GREY, apron=GREEN, walk=walk)
    outline(img)
    return img


def manager(facing: str, walk: int = 0):
    img = canvas()
    paint_body(img, facing, PURPLE, GREY, badge=True, walk=walk)
    outline(img)
    return img


def write_import(path: Path) -> None:
    name = path.stem
    digest = f"npc{name}iso"[0:22]
    uid = "n" + "".join(ch for ch in name if ch.isalnum())[:14].ljust(14, "0")
    text = S.IMPORT.replace("res://assets/jada/", "res://assets/npc/")
    path.with_suffix(".png.import").write_text(
        text.format(uid=uid, name=name, digest=digest), encoding="utf-8"
    )


def save(name: str, img) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / name
    S.write_png(path, img)
    write_import(path)
    print(" ", path.name)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "README.md").write_text(
        "# Shippable Ep1 NPC frames\n\n"
        "Waiter + manager only (4-dir idle + walk f0). Generated by "
        "`tools/make_ep1_staff.py` in diner Pass 2 palette. "
        "Replace with Desktop locked sheets when those land — keep these filenames.\n",
        encoding="utf-8",
    )
    for d in DIRS:
        save(f"waiter_idle_{d}.png", waiter(d, 0))
        save(f"waiter_walk_{d}.png", waiter(d, 1))
        save(f"manager_idle_{d}.png", manager(d, 0))
        save(f"manager_walk_{d}.png", manager(d, 1))
    print("done", OUT)


if __name__ == "__main__":
    main()
