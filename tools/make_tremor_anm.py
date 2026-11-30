"""Psy Stress Remake: writes the tremor animations (X-Ray object motion .anm, chunk 0x1100, version 5).

Usage (from the mod folder):  python -I tools/make_tremor_anm.py
Writes src/gamedata/anims/psy_stress/hands_tremor.anm and camera_tremor.anm. Same output on every run.

File format (xray-monolith xrEngine/motion.cpp COMotion::Save, envelope.h st_Key::Save):
  chunk header u32 id 0x1100, u32 size
  stringZ name, u32 frame_start, u32 frame_end, float fps, u16 version 5
  6 envelopes in order posX, posY, posZ, rotH, rotP, rotB; each:
    u8 behavior[0], u8 behavior[1], u16 key count, keys:
      float value, float time (s), u8 shape (0 = TCB), then 7 x q16 in [-32, 32] (tension, continuity, bias, param0-3)
Units: position in metres, rotation in radians. power 1.0 in game = the amplitudes below.

Each channel is a sum of sines whose frequencies are multiples of 1 / LOOP_S, so the curve loops without a seam.
"""
import math
import os
import random
import struct

LOOP_S = 4.0
FPS = 30
FRAMES = int(LOOP_S * FPS)

# channel: (peak amplitude, [(frequency Hz, weight), ...])
HANDS = {
    "posX": (0.0012, [(0.75, 0.35), (2.25, 0.20), (4.5, 0.25), (6.5, 0.20)]),
    "posY": (0.0010, [(0.5, 0.30), (2.75, 0.20), (5.0, 0.30), (7.0, 0.20)]),
    "posZ": (0.0004, [(1.25, 0.50), (4.75, 0.50)]),
    "rotH": (0.0035, [(0.75, 0.30), (3.25, 0.30), (5.5, 0.40)]),
    "rotP": (0.0045, [(0.5, 0.30), (2.5, 0.25), (4.25, 0.25), (6.25, 0.20)]),
    "rotB": (0.0030, [(1.0, 0.40), (3.75, 0.30), (6.0, 0.30)]),
}
CAMERA = {
    "posX": (0.0, []),
    "posY": (0.0, []),
    "posZ": (0.0, []),
    "rotH": (0.0030, [(0.5, 0.40), (1.25, 0.30), (2.75, 0.20), (4.25, 0.10)]),
    "rotP": (0.0040, [(0.25, 0.30), (1.0, 0.30), (2.25, 0.25), (3.75, 0.15)]),
    "rotB": (0.0020, [(0.75, 0.50), (2.0, 0.30), (3.5, 0.20)]),
}
ORDER = ["posX", "posY", "posZ", "rotH", "rotP", "rotB"]


def q16(v):
    return max(0, min(65535, int(round((v + 32.0) / 64.0 * 65535.0))))


def curve(amp, parts, rng):
    if amp == 0.0 or not parts:
        return [(0.0, 0.0)]
    for f, _ in parts:
        cycles = f * LOOP_S
        assert abs(cycles - round(cycles)) < 1e-9, f"{f} Hz does not loop in {LOOP_S} s"
    phases = [rng.uniform(0.0, 2.0 * math.pi) for _ in parts]
    raw = []
    for frame in range(FRAMES + 1):
        t = frame / FPS
        raw.append(sum(w * math.sin(2.0 * math.pi * f * t + ph) for (f, w), ph in zip(parts, phases)))
    peak = max(abs(v) for v in raw) or 1.0
    return [(frame / FPS, v / peak * amp) for frame, v in enumerate(raw)]


def envelope(keys):
    out = [struct.pack("<BBH", 1, 1, len(keys))]
    zero = q16(0.0)
    for t, v in keys:
        out.append(struct.pack("<ffB", v, t, 0))
        out.append(struct.pack("<7H", *([zero] * 7)))
    return b"".join(out)


def write(path, spec, seed):
    rng = random.Random(seed)
    body = [b"\0", struct.pack("<IIfH", 0, FRAMES, float(FPS), 5)]
    for ch in ORDER:
        amp, parts = spec[ch]
        body.append(envelope(curve(amp, parts, rng)))
    data = b"".join(body)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(struct.pack("<II", 0x1100, len(data)) + data)
    print(f"wrote {path} ({len(data) + 8} bytes)")


if __name__ == "__main__":
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "gamedata", "anims", "psy_stress")
    write(os.path.normpath(os.path.join(root, "hands_tremor.anm")), HANDS, 5610)
    write(os.path.normpath(os.path.join(root, "camera_tremor.anm")), CAMERA, 5612)
