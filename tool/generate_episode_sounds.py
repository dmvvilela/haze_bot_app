"""Render the Shorts-only reactions with Haze's existing wordless voice."""

from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

from generate_chat_sounds import RATE, hum, mix

OUT = Path(__file__).resolve().parent / "shorts" / "sounds"


def inhale():
    # One note, catching twice as the tickle builds. Leave a beat for the sneeze.
    voice = hum(1.21, [216, 272, 259, 335, 306, 396, 442], .14, .31, .38, .19, .10)
    t = np.arange(len(voice)) / RATE
    tremble = np.sin(2 * np.pi * (3.5 * t + 2 * t**2))
    return mix((0, voice * (.77 + .18 * tremble) * (.6 + .4 * t)))


def sneeze():
    # A breathy "ch" opens into a descending "oo" in Haze's usual register.
    t = np.arange(round(.31 * RATE)) / RATE
    air = sosfilt(
        butter(2, [620, 4100], fs=RATE, btype="band", output="sos"),
        np.random.default_rng(104).standard_normal(len(t)),
    )
    puff = air * .15 * (1 - np.exp(-t * 98)) * np.exp(-t * 17)
    return mix(
        (0, puff),
        (.048, hum(.38, [628, 426, 264, 236, 199], .16, .35, .33, .041, .26)),
    )


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, clip in [("inhale", inhale()), ("sneeze", sneeze())]:
        sf.write(OUT / f"{name}.wav", clip, RATE, subtype="PCM_16")
