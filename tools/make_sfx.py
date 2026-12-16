"""Synthesise the Q-Tales interface sound effects.

Pure Python, no third-party libraries, same rule as make_music.py: the sound
is generated from code, so there is nothing to license, nothing to download and
no binary art pipeline.

Outputs (assets/audio/):
  qtales_tap.wav       - a soft wooden tap for buttons
  qtales_correct.wav   - a rising two-note chime for a right answer
  qtales_incorrect.wav - a gentle low "not yet" pair of notes (never harsh)
  qtales_celebrate.wav - a short four-note arpeggio for a reward

All four are 16-bit mono 22.05 kHz PCM, well under 40 KB each.
"""
import math
import os
import struct

SR = 22050
OUT_DIR = os.path.join(
    os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio"
)


def write_wav(path, buf, peak_target):
    peak = max(abs(v) for v in buf) or 1.0
    gain = peak_target / peak
    data = bytearray()
    for v in buf:
        v = max(-1.0, min(1.0, v * gain))
        data += struct.pack("<h", int(v * 32767))
    with open(path, "wb") as f:
        f.write(b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVE")
        f.write(b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, SR, SR * 2, 2, 16))
        f.write(b"data" + struct.pack("<I", len(data)) + data)
    return len(data)


def tone(buf, freq, start, dur, amp, decay=None, harmonics=(1.0, 0.25, 0.08)):
    """Add a plucked/belled tone with an exponential tail."""
    decay = decay if decay is not None else dur * 0.6
    i0 = int(start * SR)
    i1 = min(len(buf), int((start + dur) * SR))
    for i in range(i0, i1):
        t = i / SR - start
        env = math.exp(-t / decay) * min(1.0, t / 0.004)
        s = 0.0
        for h, ha in enumerate(harmonics, start=1):
            s += ha * math.sin(2.0 * math.pi * freq * h * t)
        buf[i] += amp * env * s


def make_tap():
    n = int(0.10 * SR)
    buf = [0.0] * n
    # A short damped knock: quick attack, very fast decay, mid frequency.
    for i in range(n):
        t = i / SR
        env = math.exp(-t / 0.020) * min(1.0, t / 0.002)
        buf[i] = 0.6 * env * (
            math.sin(2 * math.pi * 660 * t) + 0.4 * math.sin(2 * math.pi * 1320 * t)
        )
    return buf


def make_correct():
    n = int(0.55 * SR)
    buf = [0.0] * n
    tone(buf, 784.00, 0.00, 0.40, 0.55, decay=0.13)   # G5
    tone(buf, 1046.50, 0.11, 0.42, 0.48, decay=0.15)  # C6
    return buf


def make_incorrect():
    n = int(0.40 * SR)
    buf = [0.0] * n
    # Two soft descending notes - a "try again" that never startles a child.
    tone(buf, 349.23, 0.00, 0.22, 0.45, decay=0.09)   # F4
    tone(buf, 293.66, 0.12, 0.26, 0.42, decay=0.10)  # D4
    return buf


def make_celebrate():
    n = int(0.95 * SR)
    buf = [0.0] * n
    for k, f in enumerate((523.25, 659.25, 783.99, 1046.50)):
        tone(buf, f, 0.075 * k, 0.55, 0.42, decay=0.17)
    return buf


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    jobs = [
        ("qtales_tap.wav", make_tap(), 0.55),
        ("qtales_correct.wav", make_correct(), 0.62),
        ("qtales_incorrect.wav", make_incorrect(), 0.55),
        ("qtales_celebrate.wav", make_celebrate(), 0.70),
    ]
    for name, buf, peak in jobs:
        path = os.path.join(OUT_DIR, name)
        size = write_wav(path, buf, peak)
        print(f"wrote {os.path.abspath(path)}  {size / 1024:.1f} KB")


if __name__ == "__main__":
    main()
