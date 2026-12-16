"""Compose and synthesise the Q-Tales background loop.

Pure Python, no third-party libraries. Everything is generated from code, so
there is nothing to license, nothing to download and no binary art pipeline -
the same rule the rest of the app's visuals follow.

Output: assets/audio/qtales_ambient.wav
  16-bit mono 22.05 kHz, 16 s, seamless loop, gentle enough to sit under reading.

The piece is a slow four-chord pad (C - Am - F - G, one chord every four
seconds) with a soft pentatonic bell that drifts over the top. Chords overlap
by a second so the ear never hears a joint, and the render tail is folded back
into the start so the loop point is inaudible.
"""
import math
import os
import struct

SR = 22050
CHORD_SECONDS = 4.0
CHORDS = [
    ("C", [261.63, 329.63, 392.00, 493.88]),   # Cmaj7
    ("Am", [220.00, 261.63, 329.63, 392.00]),  # Am7
    ("F", [174.61, 220.00, 261.63, 329.63]),   # Fmaj7
    ("G", [196.00, 246.94, 293.66, 329.63]),   # G6
]
TOTAL = CHORD_SECONDS * len(CHORDS)
TAIL = 2.0
PAD_LEVEL = 0.14
BELL_LEVEL = 0.09
PENTATONIC = [523.25, 587.33, 659.25, 783.99, 880.00, 1046.50]

OUT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..", "assets", "audio", "qtales_ambient.wav",
)


def smooth(t):
    """Cosine ease so nothing switches on or off with a click."""
    t = max(0.0, min(1.0, t))
    return 0.5 - 0.5 * math.cos(math.pi * t)


def main():
    n = int(SR * (TOTAL + TAIL))
    buf = [0.0] * n

    # --- pads -------------------------------------------------------------
    for ci, (_name, chord) in enumerate(CHORDS):
        start = ci * CHORD_SECONDS
        for k, freq in enumerate(chord):
            for det in (-1.0, 1.0):
                f = freq * (1.0 + det * 0.0026)  # gentle beating between voices
                phase = 0.7 * ci + 1.3 * k + (0.5 if det > 0 else 0.0)
                i0 = max(0, int((start - 1.0) * SR))
                i1 = min(n, int((start + CHORD_SECONDS + 1.0) * SR))
                for i in range(i0, i1):
                    t = i / SR
                    rel = t - start
                    if rel < 0.0:
                        g = smooth(rel + 1.0)          # fade in over the previous chord
                    elif rel < CHORD_SECONDS - 1.0:
                        g = 1.0
                    else:
                        g = smooth(CHORD_SECONDS - rel)  # fade out into the next one
                    if g <= 0.0:
                        continue
                    buf[i] += PAD_LEVEL * g * math.sin(2.0 * math.pi * f * t + phase)

    # --- bells ------------------------------------------------------------
    bell_times = [0.4, 1.4, 2.6, 3.6, 4.4, 5.8, 6.6, 7.8,
                  8.4, 9.6, 10.8, 11.4, 12.6, 13.6, 14.4, 15.4]
    for idx, bt in enumerate(bell_times):
        freq = PENTATONIC[(idx * 3) % len(PENTATONIC)]
        i0 = int(bt * SR)
        i1 = min(n, int((bt + 1.8) * SR))
        for i in range(i0, i1):
            t = i / SR - bt
            env = math.exp(-t / 0.45) * min(1.0, t / 0.006)
            buf[i] += BELL_LEVEL * env * math.sin(2.0 * math.pi * freq * t)
            buf[i] += BELL_LEVEL * 0.25 * env * math.sin(2.0 * math.pi * freq * 2.0 * t)

    # --- fold the tail back over the start: the loop point disappears -----
    out_n = int(SR * TOTAL)
    tail_n = n - out_n
    for i in range(tail_n):
        buf[i] += buf[out_n + i]
    buf = buf[:out_n]

    # --- one-pole low pass to take the edge off ---------------------------
    fc = 2800.0
    rc = 1.0 / (2.0 * math.pi * fc)
    alpha = (1.0 / SR) / (rc + 1.0 / SR)
    y = 0.0
    for i in range(len(buf)):
        y += alpha * (buf[i] - y)
        buf[i] = y

    # --- normalise to a quiet, child-friendly level -----------------------
    peak = max(abs(v) for v in buf) or 1.0
    gain = 0.75 / peak
    for i in range(len(buf)):
        buf[i] *= gain

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    data = bytearray()
    for v in buf:
        v = max(-1.0, min(1.0, v))
        data += struct.pack("<h", int(v * 32767))
    with open(OUT, "wb") as f:
        f.write(b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVE")
        f.write(b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, SR, SR * 2, 2, 16))
        f.write(b"data" + struct.pack("<I", len(data)) + data)

    print(f"wrote {os.path.abspath(OUT)}")
    print(f"length {TOTAL:.0f}s, {len(data) / 1024:.0f} KB, peak {peak * gain:.2f}")


if __name__ == "__main__":
    main()
