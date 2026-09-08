#!/usr/bin/env python3
"""Loop-proving placeholder wavs at the locked GameAudio filenames.

Wav binaries were never in git (see DIAGNOSIS.md). These are 16-bit mono 44.1 kHz
chirps so F5 can prove slight → Heat → Live → Outburst. Sound Engineer replaces
in place — do not rename.
"""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SFX = ROOT / "godot" / "assets" / "sfx"
MUSIC = ROOT / "godot" / "assets" / "music"
RATE = 44100

WAV_IMPORT = """[remap]

importer="wav"
type="AudioStreamWAV"
uid="uid://{uid}"
path="res://.godot/imported/{name}.wav-{digest}.sample"

[deps]

source_file="{res}"

[params]

force/8_bit=false
force/mono=true
force/max_rate=false
force/max_rate_hz=44100
edit/trim=false
edit/normalize=false
edit/loop_mode={loop}
edit/loop_begin=0
edit/loop_end=-1
compress/mode=0
"""


def clamp(s: float) -> int:
    return max(-32767, min(32767, int(s * 32767)))


def tone(freq: float, dur: float, amp: float = 0.22, attack=0.008, release=0.02) -> list[float]:
    n = int(RATE * dur)
    out = []
    for i in range(n):
        t = i / RATE
        env = 1.0
        if t < attack:
            env = t / attack
        remain = dur - t
        if remain < release:
            env *= max(remain, 0.0) / release
        out.append(math.sin(2 * math.pi * freq * t) * amp * env)
    return out


def noise(dur: float, amp: float = 0.18) -> list[float]:
    n = int(RATE * dur)
    x = 1
    out = []
    for i in range(n):
        x = (1103515245 * x + 12345) & 0x7FFFFFFF
        t = i / RATE
        env = 1.0
        if t < 0.01:
            env = t / 0.01
        if dur - t < 0.08:
            env *= max(dur - t, 0.0) / 0.08
        out.append(((x / 0x7FFFFFFF) * 2 - 1) * amp * env)
    return out


def sweep(f0: float, f1: float, dur: float, amp: float = 0.2) -> list[float]:
    n = int(RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / n
        freq = f0 + (f1 - f0) * t
        phase += 2 * math.pi * freq / RATE
        env = math.sin(math.pi * t)
        out.append(math.sin(phase) * amp * env)
    return out


def loop_bed(freqs: list[float], dur: float = 2.0, amp: float = 0.09) -> list[float]:
    n = int(RATE * dur)
    out = [0.0] * n
    for f in freqs:
        for i in range(n):
            t = i / RATE
            out[i] += math.sin(2 * math.pi * f * t) * amp
            out[i] += math.sin(2 * math.pi * (f * 1.5) * t) * amp * 0.25
    # fade edges so loop_mode forward doesn't click
    fade = int(RATE * 0.04)
    for i in range(fade):
        k = i / fade
        out[i] *= k
        out[-1 - i] *= k
    return out


def write_wav(path: Path, samples: list[float], loop: bool) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", clamp(s)) for s in samples))
    name = path.name
    digest = f"wav{path.stem}"[:22]
    uid = "w" + "".join(ch for ch in path.stem if ch.isalnum())[:14].ljust(14, "0")
    res = f"res://assets/{'music' if 'bgm_' in path.stem else 'sfx'}/{name}"
    path.with_suffix(".wav.import").write_text(
        WAV_IMPORT.format(uid=uid, name=path.stem, digest=digest, res=res, loop=1 if loop else 0),
        encoding="utf-8",
    )


def main() -> None:
    sfx = {
        "sfx_interact_slight.wav": tone(196, 0.095, 0.28) + tone(165, 0.04, 0.12),
        "sfx_heat_tick.wav": tone(880, 0.055, 0.2),
        "sfx_viral_threshold.wav": sweep(420, 1280, 0.32, 0.22),
        "sfx_going_live.wav": sweep(520, 1560, 0.28, 0.24) + tone(784, 0.12, 0.16),
        "sfx_outburst_smash.wav": noise(0.45, 0.28) + tone(90, 0.2, 0.12),
        "sfx_steal_loot.wav": tone(660, 0.08, 0.2) + tone(990, 0.07, 0.16),
        "sfx_thief.wav": tone(140, 0.18, 0.22),
        "sfx_win_venue_dominated.wav": tone(523, 0.14) + tone(659, 0.14) + tone(784, 0.22),
        "sfx_lose_bit_ended.wav": sweep(400, 120, 0.45, 0.2),
    }
    for name, samples in sfx.items():
        write_wav(SFX / name, samples, loop=False)
        print(" ", name, f"{len(samples)/RATE:.3f}s")
    beds = {
        "bgm_title.wav": loop_bed([130.81, 196.0, 261.63], 2.4, 0.08),
        "bgm_venue_01_diner.wav": loop_bed([146.83, 220.0, 293.66], 2.8, 0.07),
    }
    for name, samples in beds.items():
        write_wav(MUSIC / name, samples, loop=True)
        print(" ", name, "loop")
    print("done placeholder chirps")


if __name__ == "__main__":
    main()
