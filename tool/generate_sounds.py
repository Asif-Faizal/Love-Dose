#!/usr/bin/env python3
"""Synthesizes the small sound effects in assets/sounds/.

The sounds are generated (not downloaded) so the project has no third-party
audio licensing concerns. Re-run with: python3 tool/generate_sounds.py
"""

import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")


def write(name, samples):
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767 * 0.8))
            for s in samples
        )
        w.writeframes(frames)
    print(f"wrote {path} ({len(samples) / RATE:.2f}s)")


def env(i, n, attack=0.01, release=0.6):
    t = i / n
    a = min(1.0, t / attack) if attack > 0 else 1.0
    r = 1.0 if t < 1 - release else max(0.0, (1 - t) / release)
    return a * r


def tone(freqs, dur, shape="sine", attack=0.01, release=0.6, vol=1.0):
    n = int(RATE * dur)
    out = []
    for i in range(n):
        t = i / RATE
        f = freqs(t) if callable(freqs) else freqs
        phase = 2 * math.pi * f * t
        if shape == "sine":
            v = math.sin(phase)
        elif shape == "tri":
            v = 2 / math.pi * math.asin(math.sin(phase))
        else:
            v = 1.0 if math.sin(phase) >= 0 else -1.0
            v *= 0.35
        out.append(v * env(i, n, attack, release) * vol)
    return out


def mix(*tracks):
    n = max(len(t) for t in tracks)
    return [sum(t[i] for t in tracks if i < len(t)) / len(tracks) for i in range(n)]


def concat(*parts):
    out = []
    for p in parts:
        out.extend(p)
    return out


def pop():
    return tone(lambda t: 520 + 1400 * t * 8, 0.12, "sine", 0.005, 0.8)


def boing():
    return tone(lambda t: 180 + 90 * math.sin(2 * math.pi * 14 * t), 0.35, "tri", 0.01, 0.7)


def flip():
    random.seed(7)
    n = int(RATE * 0.07)
    return [random.uniform(-1, 1) * env(i, n, 0.05, 0.9) * 0.6 for i in range(n)]


def tick():
    return tone(1800, 0.03, "sine", 0.001, 0.9, 0.7)


def chime():
    notes = [523.25, 659.25, 783.99, 1046.5]
    parts = [tone(f, 0.18, "sine", 0.005, 0.8) for f in notes[:-1]]
    parts.append(tone(notes[-1], 0.6, "sine", 0.005, 0.9))
    return concat(*parts)


def wrong():
    return concat(
        tone(330, 0.12, "tri", 0.01, 0.5),
        tone(262, 0.25, "tri", 0.01, 0.7),
    )


def celebrate():
    notes = [523.25, 659.25, 783.99, 1046.5, 1318.5]
    seq = [tone(f, 0.11, "tri", 0.005, 0.6, 0.8) for f in notes]
    chord = mix(
        tone(523.25, 1.4, "sine", 0.01, 0.85),
        tone(659.25, 1.4, "sine", 0.01, 0.85),
        tone(783.99, 1.4, "sine", 0.01, 0.85),
        tone(1046.5, 1.4, "sine", 0.01, 0.85),
    )
    return concat(*seq, chord)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    write("pop.wav", pop())
    write("boing.wav", boing())
    write("flip.wav", flip())
    write("tick.wav", tick())
    write("chime.wav", chime())
    write("wrong.wav", wrong())
    write("celebrate.wav", celebrate())
