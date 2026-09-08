#!/usr/bin/env python3
"""Tiny 8-bit iso staff sprites so NPCs match the diner kit (not ColorRects)."""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import slice_jada_iso as S  # noqa: E402

OUT = Path(__file__).resolve().parents[1] / "godot" / "assets" / "npcs"
W, H = 48, 64
CLEAR = (0, 0, 0, 0)
BLACK = (16, 12, 14, 255)
SKIN = (200, 152, 112, 255)
SKIN_DK = (168, 120, 88, 255)
WHITE = (236, 228, 220, 255)
GREEN = (36, 78, 56, 255)
GREEN_LT = (52, 102, 72, 255)
PURPLE = (88, 56, 120, 255)
PURPLE_LT = (120, 80, 156, 255)
RED = (176, 40, 48, 255)
RED_DK = (120, 28, 32, 255)
GREY = (48, 48, 56, 255)
GREY_LT = (80, 80, 92, 255)
GOLD = (212, 164, 48, 255)
HAIR = (32, 24, 28, 255)


def canvas() -> list[list[tuple[int, int, int, int]]]:
    return [[CLEAR] * W for _ in range(H)]


def put(img, x: int, y: int, c) -> None:
    if 0 <= x < W and 0 <= y < H:
        img[y][x] = c


def fill_ellipse(img, cx: int, cy: int, rx: int, ry: int, c) -> None:
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            if ((x - cx) / max(rx, 1)) ** 2 + ((y - cy) / max(ry, 1)) ** 2 <= 1.0:
                put(img, x, y, c)


def outline(img) -> None:
    copy = [row[:] for row in img]
    for y in range(H):
        for x in range(W):
            if copy[y][x][3] == 0:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < W and 0 <= ny < H and copy[ny][nx][3] == 0:
                    put(img, nx, ny, BLACK)


def body(img, shirt, pants, apron=None) -> None:
    # Iso 3/4 facing SE (down-right), feet near bottom.
    fill_ellipse(img, 26, 18, 7, 8, SKIN)
    fill_ellipse(img, 25, 13, 8, 5, HAIR)
    put(img, 24, 18, BLACK)
    put(img, 25, 18, BLACK)
    put(img, 29, 18, BLACK)
    put(img, 30, 18, BLACK)
    for y in range(24, 42):
        t = (y - 24) / 18.0
        half = int(8 - t * 2)
        cx = 26
        for x in range(cx - half, cx + half + 1):
            c = shirt
            if apron and y >= 28 and abs(x - cx) < 5:
                c = apron
            put(img, x, y, c)
    for y in range(26, 40):
        put(img, 17, y, shirt)
        put(img, 18, y, shirt)
        put(img, 34, y, shirt)
        put(img, 35, y, shirt)
    fill_ellipse(img, 17, 40, 2, 2, SKIN_DK)
    fill_ellipse(img, 35, 40, 2, 2, SKIN)
    for y in range(42, 56):
        put(img, 22, y, pants)
        put(img, 23, y, pants)
        put(img, 29, y, pants)
        put(img, 30, y, pants)
    for x in range(20, 25):
        put(img, x, 56, BLACK)
        put(img, x, 57, BLACK)
    for x in range(28, 34):
        put(img, x, 56, BLACK)
        put(img, x, 57, BLACK)


def paint_rival():
    img = canvas()
    body(img, PURPLE_LT, GREY)
    fill_ellipse(img, 24, 12, 8, 5, HAIR)
    # phone-up idle: gold shades + phone
    put(img, 23, 18, GOLD)
    put(img, 24, 18, GOLD)
    put(img, 29, 18, GOLD)
    put(img, 30, 18, GOLD)
    for y in range(28, 36):
        put(img, 36, y, GREY)
        put(img, 37, y, GREY_LT)
    outline(img)
    return img


def paint_waiter():
    img = canvas()
    body(img, WHITE, GREY, apron=GREEN)
    # apron strap
    for y in range(24, 30):
        put(img, 24, y, GREEN_LT)
    outline(img)
    return img


def paint_manager():
    img = canvas()
    body(img, PURPLE, GREY)
    fill_ellipse(img, 24, 13, 8, 4, HAIR)
    # gold clip / badge
    put(img, 28, 30, GOLD)
    put(img, 29, 30, GOLD)
    put(img, 28, 31, GOLD)
    outline(img)
    return img


def paint_security():
    img = canvas()
    body(img, RED_DK, GREY)
    for y in range(26, 36):
        put(img, 23, y, RED)
        put(img, 24, y, RED)
        put(img, 25, y, RED)
    put(img, 29, 30, GOLD)
    put(img, 30, 30, GOLD)
    outline(img)
    return img


def paint_thief():
    img = canvas()
    body(img, GREY, GREY)
    fill_ellipse(img, 24, 16, 9, 8, GREY_LT)  # hoodie
    fill_ellipse(img, 24, 20, 6, 5, SKIN_DK)
    put(img, 21, 20, BLACK)
    put(img, 27, 20, BLACK)
    outline(img)
    return img


def write_import(path: Path) -> None:
    name = path.stem
    digest = f"npc{name}iso"[0:22]
    uid = "n" + "".join(ch for ch in name if ch.isalnum())[:14].ljust(14, "0")
    text = S.IMPORT.replace("res://assets/jada/", "res://assets/npcs/")
    path.with_suffix(".png.import").write_text(
        text.format(uid=uid, name=name, digest=digest), encoding="utf-8"
    )


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sprites = {
        "waiter": paint_waiter(),
        "manager": paint_manager(),
        "security": paint_security(),
        "thief": paint_thief(),
        "rival": paint_rival(),
    }
    for name, img in sprites.items():
        path = OUT / f"{name}.png"
        S.write_png(path, img)
        write_import(path)
        print(" ", path.name, f"{len(img[0])}x{len(img)}")
    print("done staff sprites ->", OUT)


if __name__ == "__main__":
    main()
