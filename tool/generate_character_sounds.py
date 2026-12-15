"""Regenerate Haze's five wordless expressions with the voice studio Python.

Run .voice-studio/bin/python tool/generate_character_sounds.py from the repo.
The voice is synthesized from scratch. The vowel formants move independently
of the pitch contour, so the same little character can hum, laugh and ask.
"""

from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.interpolate import PchipInterpolator
from scipy.signal import butter, resample_poly, sosfilt

OUT = Path(__file__).resolve().parents[1] / "assets" / "sounds"
sr = 24000
rng = np.random.default_rng(12)


def envelope(x, attack=0.1, release=0.2):
    return (
        np.sin(np.minimum(1, x / attack) * np.pi / 2) ** 1.5
        * np.sin(np.minimum(1, (1 - x) / release) * np.pi / 2) ** 1.5
    )


def vowel(d, notes, shape="uo", mode=0.65, vol=1.0, a=0.13, r=0.26):
    t = np.arange(round(d * sr)) / sr
    x = t / d

    def smooth(y):
        return PchipInterpolator(np.linspace(0, 1, len(y)), y)(x)

    f = smooth(notes) * (
        1 + 0.009 * np.sin(t * 2 * np.pi * 6 + 0.4) + 0.004 * np.sin(t * 2 * np.pi * 13)
    )
    p = np.cumsum(2 * np.pi * f / sr)
    F = {
        "m": (290, 1050, 2000),
        "o": (540, 985, 2430),
        "a": (810, 1410, 2670),
        "e": (590, 2060, 2630),
        "i": (325, 2400, 3170),
        "u": (355, 856, 2250),
    }
    coords = [smooth([F[k][i] for k in shape]) for i in range(3)]
    s = 0.0
    for n in range(1, 16):
        freq = n * f
        amp = (
            0.46 / n**1.65
            + sum(
                g * np.exp(-0.5 * ((freq - c) / w) ** 2)
                for c, w, g in zip(coords, [178, 224, 320], [0.84, 0.37, 0.11])
            )
            / n**0.6
        )
        s += np.sin(n * p + mode * np.sin(2 * p + 0.4) * 0.12) * amp
    s += 0.38 * np.sin(p) + 0.085 * np.sin(1.003 * p + 0.3) + 0.062 * np.sin(2.008 * p)
    s += 0.025 * sosfilt(
        butter(2, [510, 3100], fs=sr, btype="band", output="sos"),
        rng.normal(size=len(t)),
    )
    e = envelope(x, a, r) * (0.77 + 0.23 * np.sin(np.pi * x))
    return s * e * vol / np.max(abs(s))


def join(*parts):
    return np.concatenate(
        [np.zeros(round(x * sr)) if isinstance(x, float) else x for x in parts]
    )


def chirp(d, start, end, vol=0.23):
    t = np.arange(round(d * sr)) / sr
    f = start + (end - start) * np.sin(t / d * np.pi / 2) ** 2
    p = np.cumsum(f * 2 * np.pi / sr)
    return vol * envelope(t / d, 0.12, 0.57) * (np.sin(p) + 0.09 * np.sin(2 * p))


hi = join(
    vowel(0.136, [322, 392, 366], "mu", vol=0.76),
    0.042,
    vowel(0.273, [373, 508, 487, 452], "ueii", r=0.4),
    0.012,
    chirp(0.105, 722, 813, 0.19),
)
think = join(vowel(0.51, [285, 246, 235, 245, 331], "ummmu", vol=0.71, a=0.28, r=0.31))
aha = join(
    chirp(0.089, 526, 633, 0.23),
    0.034,
    vowel(0.24, [307, 435, 401], "oaa", a=0.05),
    0.023,
    vowel(0.18, [493, 432, 384], "auu", r=0.59, vol=0.79),
)
giggle = join(
    vowel(0.121, [445, 494, 367], "eee", a=0.22, vol=0.78),
    0.052,
    vowel(0.135, [435, 489, 355], "iee", vol=0.71),
    0.05,
    vowel(0.194, [398, 452, 290], "eeu", vol=0.65, r=0.57),
)
calm = join(
    vowel(
        0.89, [229, 278, 292, 267, 242, 219, 216], "mmoooummm", vol=0.58, a=0.27, r=0.45
    )
)


def write_clips():
    # Preserve the relative loudness of the original audition across clips.
    parts = {"greet": hi, "ponder": think, "aha": aha, "giggle": giggle, "hum": calm}
    clips = {}
    for name, part in parts.items():
        samples = join(0.032, part, 0.09)
        samples += np.roll(samples, 843) * 0.054 + np.roll(samples, 1572) * 0.028
        clips[name] = resample_poly(np.tanh(samples * 0.97), 2, 3)
    peak = max(np.max(np.abs(c)) for c in clips.values())
    for name, samples in clips.items():
        sf.write(OUT / f"{name}.wav", samples * 0.255 / peak, 16000, subtype="PCM_16")


if __name__ == "__main__":
    write_clips()
