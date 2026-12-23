"""Render the installer's original, single-shot winter cue using only the standard library."""
from io import BytesIO
from math import exp, pi, sin
import struct
import wave


def selection_chime():
    # Two overlapping glass tones above the opening F minor chord of Answer.
    rate = 44100
    length = 0.64
    data = bytearray()
    for i in range(round(rate * length)):
        t = i / rate
        sample = 0.0
        for start, hz, level in ((0.0, 1046.50, 0.058), (0.067, 1396.91, 0.069)):
            dt = t - start
            if dt < 0:
                continue
            phase = 2 * pi * hz * dt
            sound = (sin(phase) + 0.19 * sin(2.014 * phase) * exp(-18 * dt)
                     + 0.11 * sin(3.86 * phase) * exp(-49 * dt))
            sample += level * (1 - exp(-490 * dt)) * exp(-10.5 * dt) * sound
        sample *= min(1.0, (length - t) / 0.04)
        data.extend(struct.pack("<h", round(sample * 32767)))
    output = BytesIO()
    with wave.open(output, "wb") as cue:
        cue.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        cue.writeframes(data)
    return output.getvalue()
