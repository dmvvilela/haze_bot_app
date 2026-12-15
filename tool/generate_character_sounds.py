"""Render the five original, wordless Haze reactions with the voice studio.

Use .voice-studio/bin/python tool/generate_character_sounds.py from the repo.
"""

from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.interpolate import PchipInterpolator
from scipy.signal import butter, resample_poly, sosfilt

RATE = 24000
OUT = Path(__file__).resolve().parents[1] / "assets/sounds"
rng = np.random.default_rng(34)


def syllable(length, pitch, volume, air=0.048, attack=0.016):
    # Glide between pitches. A short, noisy onset and decaying upper
    # harmonics keep a soft body to the sound without a sustained buzz.
    t = np.arange(round(length * RATE)) / RATE
    u = t / length
    f = PchipInterpolator(np.linspace(0, 1, len(pitch)), pitch)(u)
    f *= 1 + 0.007 * np.sin(t * 35) + 0.002 * np.sin(t * 103)
    p = np.cumsum(f * 2 * np.pi / RATE)
    env = np.sin(np.pi / 2 * np.minimum(1, t / attack)) ** 2
    env *= np.sin(np.pi / 2 * np.minimum(1, (1 - u) / 0.59)) ** 2
    sound = np.sin(p + 0.2 * np.exp(-t * 29) * np.sin(2.02 * p)) + 0.11 * np.sin(
        2.006 * p + 0.28
    )
    sound += 0.12 * np.sin(p * 0.501 + 0.2) + 0.09 * np.sin(p * 3.01) * np.exp(-t * 18)
    sound += 0.075 * np.sin(2.72 * p + 0.1) * np.exp(-t * 44)
    sound *= np.exp(-u * (0.56 if attack > 0.03 else 1.05))
    breath = sosfilt(
        butter(2, [630, 3600], fs=RATE, btype="band", output="sos"),
        rng.standard_normal(len(t)),
    )
    sound += air * breath * (0.65 + 0.35 * np.sin(p)) * (np.exp(-t * 30) + 0.19)
    return volume * sound * env


def chime(freq, vol):
    t = np.arange(round(0.37 * RATE)) / RATE
    p = 2 * np.pi * freq * t
    x = np.sin(p) + 0.16 * np.sin(p * 2.05) * np.exp(-t * 22) + 0.11 * np.sin(p * 0.5)
    return (
        vol
        * x
        * (1 - np.exp(-t * 450)) ** 2
        * np.exp(-t * 17)
        * np.minimum(1, (0.37 - t) * 19)
    )


def phrase(*parts):
    end = max(onset + len(wave) / RATE for onset, wave in parts)
    samples = np.zeros(round((end + 0.16) * RATE))
    for onset, wave in parts:
        start = round((onset + 0.028) * RATE)
        samples[start : start + len(wave)] += wave
    # Start with the same two short reflections as the spoken voice.
    for delay, gain in [(843, 0.076), (1572, 0.038), (2140, 0.022)]:
        samples[delay:] += samples[:-delay] * gain
    return resample_poly(samples, 2, 3)


def render():
    return {
        "greet": phrase(
            (0, syllable(0.17, [342, 451, 428], 0.70)),
            (0.17, syllable(0.32, [500, 659, 661, 616], 0.90)),
            (0.204, chime(987.77, 0.295)),
        ),
        "ponder": phrase(
            (0, syllable(0.29, [334, 316, 291, 295], 0.45, 0.12, 0.058)),
            (0.273, syllable(0.285, [295, 312, 376, 428], 0.584, 0.106, 0.036)),
            (0.388, chime(587.33, 0.134)),
        ),
        "aha": phrase(
            (0, syllable(0.22, [370, 455, 421, 392], 0.67)),
            (0.246, syllable(0.212, [644, 789, 774], 0.77)),
            (0.275, chime(1174.66, 0.276)),
        ),
        "giggle": phrase(
            (0, syllable(0.145, [525, 648, 522, 461], 0.79, 0.52, 0.029)),
            (0.152, syllable(0.144, [559, 735, 592, 515], 0.67, 0.48, 0.024)),
            (0.35, syllable(0.255, [495, 588, 483, 365], 0.49, 0.50, 0.043)),
        ),
        "hum": phrase(
            (
                0,
                syllable(0.75, [282, 332, 329, 302, 281, 246, 233], 0.56, 0.126, 0.103),
            ),
            (0.076, syllable(0.53, [479, 493, 441, 418], 0.124, 0.054, 0.1)),
        ),
    }


def write_clips():
    clips = render()
    # Match peaks across the set once, preserving the quieter thinking
    # and resting sounds.
    peak = max(np.max(abs(a)) for a in clips.values())
    for name, wave in clips.items():
        sf.write(OUT / f"{name}.wav", wave * 0.225 / peak, 16000, subtype="PCM_16")


if __name__ == "__main__":
    write_clips()
