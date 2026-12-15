"""Render the wordless part of Haze's chat vocabulary, shared by both languages."""

from pathlib import Path

import numpy as np
import soundfile as sf
from generate_character_sounds import RATE, chime
from generate_character_sounds import syllable as pip
from scipy.interpolate import PchipInterpolator
from scipy.signal import butter, resample_poly, sosfilt

OUT = Path(__file__).resolve().parents[1] / "assets/voices/chat"
sr = RATE
rng = np.random.default_rng(27)


def zero(d):
    return np.zeros(round(d * sr))


def hum(length, pitch, level, bright=0.28, breath=0.04, attack=0.04, release=0.18):
    a = zero(length)
    t = np.arange(len(a)) / sr
    f = PchipInterpolator(np.linspace(0, length, len(pitch)), pitch)(t)
    p = np.cumsum(
        2
        * np.pi
        * f
        * (1 + 0.009 * np.sin(2 * np.pi * 5.1 * t) + 0.004 * np.sin(48 * t))
        / sr
    )
    m = bright * (0.6 + 0.4 * np.sin(np.pi * t / length))
    # Rounded lower note and two changing upper partials
    wobble = 0.045 * np.sin(2 * np.pi * 46 * t)
    a += np.sin(p + wobble) * (1 - 0.13 * m)
    a += (
        m * np.sin(2 * p + 0.24)
        + 0.27 * m * np.sin(3 * p + 0.7)
        + 0.17 * m * np.sin(4 * p + 0.19)
    )
    a += 0.11 * np.sin(p * 0.996 + 0.08) + 0.095 * np.sin(p * 1.5 + 0.55)
    wind = sosfilt(
        butter(2, [500, 3400], fs=sr, btype="band", output="sos"),
        rng.standard_normal(len(a)),
    )
    a += breath * wind * (0.57 - 0.43 * np.cos(p)) * (1 + np.exp(-t * 16))
    a *= (
        np.sin(np.clip(t / attack, 0, 1) * np.pi / 2) ** 2
        * np.sin(np.clip((length - t) / release, 0, 1) * np.pi / 2) ** 2
    )
    return a * level * (0.95 + 0.05 * np.sin(2 * np.pi * 6.13 * t))


def mix(*ev):
    wave = np.zeros(max(round(t * sr) + len(a) for t, a in ev) + round(sr * 0.112))
    for t, a in ev:
        start = round(t * sr)
        wave[start : start + len(a)] += a
    for d, level in [(843, 0.063), (1572, 0.034), (2280, 0.019)]:
        wave[d:] += wave[:-d] * level
    return wave


# A familiar pair of upward notes. The last note becomes a little question
# during play, or returns in slow motion when Haze settles down.
wake = mix(
    (0, pip(0.155, [312, 412, 389], 0.158)),
    (0.15, pip(0.25, [452, 621, 576, 579], 0.20)),
    (0.197, chime(871, 0.076)),
)
question = mix(
    (0.0, hum(0.27, [262, 276, 246, 226], 0.104, 0.22, 0.06, 0.04, 0.125)),
    (0.26, hum(0.44, [223, 212, 238, 332, 375], 0.14, 0.24, 0.072, 0.07, 0.175)),
    (0.485, pip(0.231, [466, 598, 664], 0.057, 0.045, 0.03)),
)
puzzled = mix(
    (0.0, pip(0.115, [435, 403, 382], 0.125)),
    (0.16, pip(0.126, [395, 368, 365], 0.11)),
    (0.305, hum(0.35, [205, 188, 223, 260], 0.078, 0.17, 0.099, 0.04, 0.15)),
)
discovery = mix(
    (0, hum(0.186, [217, 258, 309], 0.114, 0.25, 0.08, 0.025, 0.06)),
    (0.123, pip(0.226, [413, 601, 608], 0.178)),
    (0.248, chime(911, 0.091)),
    (0.31, chime(1212, 0.047)),
)
laugh = mix(
    (0, hum(0.174, [336, 460, 365, 312], 0.13, 0.24, 0.32, 0.025, 0.084)),
    (0.16, hum(0.183, [363, 493, 411, 300], 0.131, 0.265, 0.27, 0.023, 0.11)),
    (0.356, hum(0.242, [332, 395, 288, 262], 0.107, 0.215, 0.31, 0.033, 0.15)),
    (0.01, pip(0.14, [520, 605, 552], 0.064)),
    (0.179, pip(0.157, [549, 646, 523], 0.059)),
    (0.429, pip(0.167, [501, 469, 401], 0.039)),
)
company = mix(
    (0.0, hum(0.4, [246, 280, 249, 233], 0.091, 0.135, 0.088, 0.092, 0.17)),
    (0.373, hum(0.72, [227, 245, 251, 226, 211, 209], 0.108, 0.18, 0.093, 0.123, 0.39)),
    (0.408, hum(0.58, [339, 369, 362, 329, 317], 0.027, 0.1, 0.02, 0.16, 0.31)),
)
sleep = mix(
    (
        0.0,
        hum(
            0.644, [190, 241, 267, 242, 201, 174, 164], 0.089, 0.19, 0.162, 0.142, 0.35
        ),
    ),
    (0.215, pip(0.415, [366, 352, 305, 259], 0.049, 0.055, 0.102)),
)


# Each mood has a signature contour. Repeat a note, leave a gap, or answer
# it at a different pitch. A comforting hum never ends with a sharp chime.
def note(length, *pitch):
    return hum(
        length, pitch, 0.116, 0.2, 0.085, min(0.065, length * 0.23), length * 0.42
    )


def chirp(*pitch):
    return pip(0.162, pitch, 0.143)


def voices():
    yield (
        "welcome",
        (
            wake,
            mix(
                (0, chirp(310, 398, 384)),
                (0.17, chirp(392, 522, 487)),
                (0.33, chirp(486, 590, 580)),
            ),
            mix(
                (0, note(0.36, 245, 360, 299)),
                (0.32, pip(0.25, [374, 533, 488], 0.155)),
            ),
            mix((0, chirp(427, 490, 420)), (0.217, note(0.365, 325, 507, 420))),
            mix(
                (0, note(0.19, 292, 370, 344)),
                (0.18, chirp(384, 536, 512)),
                (0.247, chime(768, 0.084)),
            ),
        ),
    )
    yield (
        "thankful",
        (
            mix(
                (0, note(0.25, 282, 351, 330)),
                (0.226, note(0.36, 330, 352, 284)),
                (0.25, chime(654, 0.052)),
            ),
            mix((0, note(0.42, 302, 363, 281)), (0.43, chirp(406, 479, 439))),
            mix((0, chirp(419, 541, 519)), (0.136, note(0.411, 323, 354, 289))),
            mix((0, note(0.6, 310, 364, 328, 352, 285)), (0.086, chime(665, 0.057))),
            mix((0, note(0.185, 280, 308)), (0.22, note(0.45, 343, 395, 284))),
        ),
    )
    yield (
        "hug",
        (
            mix(
                (0, note(0.76, 216, 284, 283, 254, 238)),
                (0.064, hum(0.625, [323, 422, 394, 352], 0.03)),
            ),
            mix(
                (0, note(0.247, 243, 251, 232)),
                (0.211, note(0.536, 244, 286, 262, 245)),
            ),
            mix((0, note(0.85, 232, 268, 241, 259, 227))),
            mix((0, note(0.4, 273, 323, 282)), (0.352, note(0.379, 251, 269, 237))),
            mix(
                (0, note(0.676, 255, 287, 256, 248)),
                (0.15, hum(0.475, [376, 433, 393], 0.022)),
            ),
        ),
    )
    yield (
        "proud",
        (
            discovery,
            mix(
                (0, chirp(360, 433)),
                (0.17, chirp(441, 522)),
                (0.31, pip(0.29, [524, 668, 625], 0.156)),
                (0.398, chime(988, 0.09)),
            ),
            mix(
                (0, note(0.253, 276, 349, 352)),
                (0.213, chirp(490, 635, 577)),
                (0.35, chime(866, 0.08)),
            ),
            mix(
                (0, chirp(480, 432)),
                (0.209, chirp(558, 646, 638)),
                (0.41, chirp(573, 697, 686)),
            ),
            mix(
                (0, note(0.33, 252, 341, 367)),
                (0.287, pip(0.25, [506, 731, 677], 0.157)),
                (0.36, chime(1014, 0.073)),
            ),
        ),
    )
    yield (
        "caring",
        (
            company,
            mix(
                (0, note(0.689, 222, 273, 258, 228)),
                (0.15, hum(0.41, [315, 376, 326], 0.022)),
            ),
            mix((0, note(0.34, 221, 253, 230)), (0.381, note(0.456, 211, 238, 209))),
            mix((0, note(0.793, 228, 254, 251, 232, 204))),
            mix(
                (0, note(0.262, 257, 254, 237)), (0.24, note(0.633, 210, 243, 222, 206))
            ),
        ),
    )
    yield (
        "peaceful",
        (
            sleep,
            mix((0, note(0.875, 219, 251, 246, 217, 190, 173))),
            mix((0, note(0.31, 239, 232, 221)), (0.311, note(0.6, 202, 218, 188, 167))),
            mix(
                (0, note(0.622, 259, 267, 232, 192)),
                (0.192, hum(0.458, [366, 344, 296, 282], 0.018)),
            ),
            mix((0, note(0.44, 218, 221, 197)), (0.387, note(0.47, 191, 203, 182))),
        ),
    )
    yield (
        "playful",
        (
            laugh,
            mix(
                (0, chirp(480, 585, 398)),
                (0.151, chirp(535, 646, 452)),
                (0.319, note(0.241, 336, 402, 285)),
            ),
            mix(
                (0, note(0.2, 342, 442, 303)),
                (0.21, note(0.189, 337, 437, 310)),
                (0.27, chime(802, 0.057)),
            ),
            mix((0, chirp(490, 683, 501)), (0.192, chirp(419, 646, 451))),
            mix(
                (0, note(0.185, 312, 376, 309)),
                (0.178, chirp(486, 660, 495)),
                (0.379, chirp(500, 590, 436)),
            ),
        ),
    )
    yield (
        "curious",
        (
            question,
            puzzled,
            mix((0, note(0.286, 275, 237, 251)), (0.332, note(0.316, 273, 286, 407))),
            mix(
                (0, note(0.563, 274, 239, 231, 284, 394)),
                (0.31, hum(0.264, [359, 423, 537], 0.031)),
            ),
            mix(
                (0, chirp(387, 360, 340)),
                (0.201, pip(0.362, [317, 348, 476, 539], 0.146)),
            ),
        ),
    )
    yield (
        "listening",
        (
            mix((0, note(0.423, 240, 296, 252))),
            mix((0, note(0.176, 274, 264)), (0.18, note(0.265, 259, 301, 286))),
            mix((0, note(0.521, 239, 229, 271, 253))),
            mix((0, note(0.266, 242, 276, 252)), (0.267, note(0.266, 261, 271, 246))),
            mix((0, note(0.398, 259, 263, 299, 277))),
        ),
    )


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for mood, clips in voices():
        for i, wave in enumerate(clips, 1):
            audio = resample_poly(np.tanh(wave * 1.24), 2, 3)
            sf.write(OUT / f"{mood}_{i}.wav", audio, 16000, subtype="PCM_16")
