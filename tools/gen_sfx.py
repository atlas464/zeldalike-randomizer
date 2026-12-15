#!/usr/bin/env python3
"""Generate the bow-shot sound effect.

Run from the repo root:  python tools/gen_sfx.py
Uses only the standard library. Writes a 16-bit mono WAV into assets/audio/sfx/.
Everything is deterministic, so re-running gives identical output.
"""
import math
import os
import random
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO = os.path.join(ROOT, "assets", "audio", "sfx")
RATE = 22050


def _clamp(sample):
    return max(-1.0, min(1.0, sample))


def _write_wav(name, samples):
    os.makedirs(AUDIO, exist_ok=True)
    path = os.path.join(AUDIO, name)
    with wave.open(path, "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", int(_clamp(sample) * 32767.0)) for sample in samples
        )
        handle.writeframes(frames)
    return path


def _attack_decay(t, attack, decay):
    if t < attack:
        return t / attack
    return math.exp(-(t - attack) / decay)


def _sword_swing():
    """Short whoosh plus a descending metallic chirp. No footstep content."""
    rng = random.Random(1)
    duration = 0.16
    count = int(RATE * duration)
    samples = []
    lowpass = 0.0
    phase = 0.0
    for i in range(count):
        t = i / float(RATE)
        noise = rng.uniform(-1.0, 1.0)
        # Cutoff falls through the swing so the whoosh passes by.
        cutoff = 0.62 * math.exp(-t / 0.055) + 0.05
        lowpass += cutoff * (noise - lowpass)
        whoosh = lowpass * _attack_decay(t, 0.006, 0.04)
        freq = 1680.0 * math.exp(-t / 0.045) + 320.0
        phase += 2.0 * math.pi * freq / RATE
        tone = math.sin(phase) * _attack_decay(t, 0.0015, 0.028)
        click = math.sin(2.0 * math.pi * 2100.0 * t) * _attack_decay(t, 0.0004, 0.003)
        samples.append((whoosh * 0.8 + tone * 0.42 + click * 0.28) * 0.7)
    return samples


def _enemy_hit():
    """Soft blade impact: a click, a short thud, and a little grit."""
    rng = random.Random(2)
    duration = 0.12
    count = int(RATE * duration)
    samples = []
    lowpass = 0.0
    for i in range(count):
        t = i / float(RATE)
        thump = math.sin(2.0 * math.pi * 150.0 * t) * _attack_decay(t, 0.001, 0.035)
        slap = math.sin(2.0 * math.pi * 720.0 * t) * _attack_decay(t, 0.0003, 0.01)
        noise = rng.uniform(-1.0, 1.0)
        lowpass += 0.4 * (noise - lowpass)
        grit = lowpass * _attack_decay(t, 0.0008, 0.016)
        samples.append((thump * 0.75 + slap * 0.4 + grit * 0.5) * 0.75)
    return samples


def _bow_shot():
    """A short bowstring twang and the rush of an arrow leaving the string."""
    rng = random.Random(3)
    duration = 0.22
    count = int(RATE * duration)
    samples = []
    lowpass = 0.0
    phase = 0.0
    phase2 = 0.0
    for i in range(count):
        t = i / float(RATE)
        freq = 740.0 * math.exp(-t / 0.06) + 180.0
        phase += 2.0 * math.pi * freq / RATE
        phase2 += 2.0 * math.pi * (freq * 2.02) / RATE
        twang = (math.sin(phase) * 0.7 + math.sin(phase2) * 0.3) * _attack_decay(t, 0.002, 0.05)
        noise = rng.uniform(-1.0, 1.0)
        lowpass += 0.35 * (noise - lowpass)
        rush = lowpass * _attack_decay(t, 0.004, 0.03)
        tick = math.sin(2.0 * math.pi * 1800.0 * t) * _attack_decay(t, 0.0003, 0.004)
        samples.append((twang * 0.75 + rush * 0.35 + tick * 0.2) * 0.8)
    return samples


def main():
    shot = _write_wav("sfx_bow_shot.wav", _bow_shot())
    print(shot)


if __name__ == "__main__":
    main()
