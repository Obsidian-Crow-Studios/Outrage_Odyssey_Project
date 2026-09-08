#!/usr/bin/env python3
"""Inventory Episode 1 diner assets vs ArtSource / Desktop lock paths."""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / "godot"
ART = ROOT / "ArtSource"
OUT = ROOT / "diagnosis_artifacts"


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


def png_wh(path: Path) -> str:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        return "not-png"
    import struct

    w, h = struct.unpack(">II", data[16:24])
    return f"{w}x{h}"


def tracked(rel: str) -> bool:
    r = subprocess.run(
        ["git", "-C", str(ROOT), "ls-files", rel],
        capture_output=True,
        text=True,
        check=False,
    )
    return bool(r.stdout.strip())


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    jada_lock = [
        "idle_se.png",
        "idle_ne.png",
        "idle_sw.png",
        "idle_nw.png",
        "walk_se_00.png",
        "walk_se_01.png",
        "walk_ne_00.png",
        "walk_ne_01.png",
        "walk_ne_02.png",
        "walk_ne_03.png",
        "walk_nw_00.png",
        "walk_nw_01.png",
        "walk_nw_02.png",
        "walk_nw_03.png",
    ]
    jada_desktop = [f"jada_walk_{d}_{i:02d}.png" for d in ("se", "sw") for i in range(4)]
    npc_lock = []
    for role, walks in (
        ("waiter", True),
        ("manager", False),
        ("rival", True),
        ("thief", False),
        ("security", False),
    ):
        for d in ("se", "sw", "ne", "nw"):
            npc_lock.append(f"{role}_idle_{d}.png")
            if walks:
                npc_lock.append(f"{role}_walk_{d}.png")
    sfx = [
        "sfx_interact_slight.wav",
        "sfx_heat_tick.wav",
        "sfx_viral_threshold.wav",
        "sfx_going_live.wav",
        "sfx_outburst_smash.wav",
        "sfx_steal_loot.wav",
        "sfx_thief.wav",
        "sfx_win_venue_dominated.wav",
        "sfx_lose_bit_ended.wav",
    ]
    bgm = [
        "bgm_title.wav",
        "bgm_venue_01_diner.wav",
        "bgm_rival_midboss.wav",
        "bgm_final_boss.wav",
        "bgm_ending.wav",
    ]
    report = {
        "artsource_sheets": {},
        "jada_pass2": {},
        "jada_desktop_walk": {},
        "npc_lock": {},
        "npc_placeholders": {},
        "audio_sfx": {},
        "audio_bgm": {},
        "wav_tracked_in_git": False,
        "npc_lock_png_tracked_in_git": False,
    }
    for name in (
        "Jada/jada-pass2-4dir.png",
        "Jada/jada-walk-ne-nw.png",
        "tilesets/diner-iso-walls-floors.png",
        "tilesets/diner-iso-furniture.png",
        "tilesets/diner-iso-furniture-broken.png",
    ):
        p = ART / name
        report["artsource_sheets"][name] = {
            "exists": p.exists(),
            "size": p.stat().st_size if p.exists() else 0,
            "dims": png_wh(p) if p.exists() else None,
            "tracked": tracked(f"ArtSource/{name}"),
        }
    p2 = GODOT / "assets" / "jada" / "pass2"
    for name in jada_lock:
        p = p2 / name
        report["jada_pass2"][name] = {
            "exists": p.exists(),
            "size": p.stat().st_size if p.exists() else 0,
            "dims": png_wh(p) if p.exists() else None,
        }
    for name in jada_desktop:
        p = p2 / name
        report["jada_desktop_walk"][name] = p.exists()
    npc_dir = GODOT / "assets" / "npc"
    for name in npc_lock:
        p = npc_dir / name
        report["npc_lock"][name] = p.exists()
    ph = GODOT / "assets" / "npcs"
    for name in ("waiter.png", "manager.png", "rival.png", "thief.png", "security.png"):
        p = ph / name
        report["npc_placeholders"][name] = {
            "exists": p.exists(),
            "size": p.stat().st_size if p.exists() else 0,
            "dims": png_wh(p) if p.exists() else None,
        }
    for name in sfx:
        p = GODOT / "assets" / "sfx" / name
        report["audio_sfx"][name] = p.exists()
    for name in bgm:
        p = GODOT / "assets" / "music" / name
        report["audio_bgm"][name] = p.exists()
    report["wav_tracked_in_git"] = bool(
        subprocess.run(
            ["git", "-C", str(ROOT), "ls-files", "*.wav"],
            capture_output=True,
            text=True,
            check=False,
        ).stdout.strip()
    )
    report["npc_lock_present_count"] = sum(1 for v in report["npc_lock"].values() if v)
    report["npc_lock_expected"] = len(npc_lock)
    report["jada_desktop_present_count"] = sum(1 for v in report["jada_desktop_walk"].values() if v)
    report["sfx_present_count"] = sum(1 for v in report["audio_sfx"].values() if v)
    report["bgm_present_count"] = sum(1 for v in report["audio_bgm"].values() if v)
    out = OUT / "asset_inventory.json"
    out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(out)
    print(
        "npc_lock",
        report["npc_lock_present_count"],
        "/",
        report["npc_lock_expected"],
        "sfx",
        report["sfx_present_count"],
        "bgm",
        report["bgm_present_count"],
        "jada_desktop",
        report["jada_desktop_present_count"],
    )


if __name__ == "__main__":
    main()
