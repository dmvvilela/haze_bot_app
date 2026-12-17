"""Haze's garden score and foley. All instruments are synthesized locally.

Run python3 tool/generate_world_audio.py with NumPy, SciPy and SoundFile.
Music wraps across the bar line, including room reflections and bass releases.
"""

from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 32000
OUT = Path(__file__).resolve().parents[1] / "assets/sounds/world"
TAU = 2 * np.pi
rng = np.random.default_rng(472)


def clock(seconds):
    return np.arange(round(seconds * RATE)) / RATE


def noise(t, lo, hi, *, source=rng):
    band = butter(2, [lo, hi], fs=RATE, btype="band", output="sos")
    x = sosfilt(band, source.standard_normal(len(t)))
    return x / np.std(x)


def fade(t, attack, release):
    def ramp(x):
        return np.sin(np.minimum(x, 1) * np.pi / 2) ** 2

    return ramp(t / attack) * ramp((t[-1] - t) / release)


def key(pitch):
    return 440 * 2 ** ((pitch - 69) / 12)


def instrument(kind, pitch, length):
    t = clock(length)
    f = key(pitch) * rng.uniform(.9994, 1.0006)
    p = TAU * f * t
    if kind == "reed":
        # A little breath and delayed vibrato on the long answers.
        p += .21 * np.sin(TAU * 4.5 * t) * np.minimum(t * 1.6, 1)
        p += .6 * np.exp(-t * 33)
        x = np.sin(p) + .12 * np.sin(2 * p) + .044 * np.sin(3 * p)
        x += .014 * noise(t, 1100, 3900) * (1 + 3 * np.exp(-15 * t))
        return x * fade(t, .12, length * .44) * np.exp(-t * .74)
    if kind == "pad":
        x = .55 * np.sin(p * .9985) + .45 * np.sin(p * 1.002)
        x += .11 * np.sin(p * 2.004 + .5)
        return x * fade(t, .64, length * .46)
    if kind == "bass":
        p += .52 * np.sin(p) * np.exp(-t * 14)
        x = np.sin(p) + .36 * np.sin(p * 2) + .09 * np.sin(p * 3)
        return x * fade(t, .016, length * .32) * np.exp(-1.6 * t)
    if kind in ("felt", "nylon"):
        slow = kind == "felt"
        rate = 1.18 if slow else 2.35
        partials = [1, .32, .17, .057, .02] if slow else [1, .43, .12, .15, .04, .04]
        x = np.zeros_like(t)
        for n, a in enumerate(partials, 1):
            q = p * n * (1 + .00015 * n**2)
            x += a * (.65 * np.sin(q) + .35 * np.sin(q * 1.002)) * np.exp(
                -t * rate * (.6 + .4 * n)
            )
        x += .045 * noise(t, 480, 4000) * np.exp(-t * 55)
        return x * fade(t, .013 if slow else .007, min(.25, length * .4))
    # Rounded wooden tine during the day, longer celesta resonance at night.
    decay = 1.74 if kind == "bell" else 3.4
    x = np.sin(p + .28 * np.sin(p * 2.01) * np.exp(-t * 10))
    x += .28 * np.sin(p * 2.006) * np.exp(-t * 4)
    x += .16 * np.sin(p * 4.12) * np.exp(-t * 15)
    x += .072 * np.sin(p * 2.72) * np.exp(-t * 39)
    return x * fade(t, .006, length * .32) * np.exp(-decay * t)


# Bass, three close voices and an open top. One chord per bar.
D = (38, 57, 62, 66, 71)
G = (43, 54, 59, 62, 69)
A = (45, 55, 59, 62, 64)
Bm = (35, 54, 57, 62, 66)
Em = (40, 55, 59, 62, 66)
Fs = (42, 57, 61, 64, 69)
CHANGES = [
    D, G, D, A, Bm, G, Em, A,
    G, Fs, Em, D, G, Bm, Em, A,
    D, G, Bm, Fs, G, A, D, A,
]

# Each entry is a four-slot melodic phrase. Space lets the garden answer.
TUNE = [
    (69, 74, 78, 76), (74, 71, 0, 69), (66, 69, 74, 0), (0, 0, 71, 73),
    (74, 78, 81, 78), (79, 76, 74, 71), (69, 66, 64, 0), (0, 0, 0, 0),
    (71, 74, 78, 79), (76, 73, 69, 0), (67, 71, 76, 74), (69, 0, 0, 0),
    (0, 0, 71, 74), (78, 76, 74, 0), (71, 69, 67, 66), (64, 0, 0, 0),
    (69, 74, 78, 76), (74, 71, 0, 69), (66, 69, 74, 78), (76, 73, 69, 0),
    (71, 74, 79, 78), (76, 71, 69, 0), (66, 69, 74, 0), (0, 0, 0, 0),
]


def mix(track, at, x, gain, pan=0):
    start = round(at * RATE) % len(track)
    part = x[:, None] * gain * np.sqrt(np.array([1 - pan, 1 + pan]) / 2)
    n = min(len(x), len(track) - start)
    track[start : start + n] += part[:n]
    track[: len(x) - n] += part[n:]


def score(night):
    beats, bpm = (3, 66) if night else (4, 88)
    beat = 60 / bpm
    total = round(len(CHANGES) * beats * beat * RATE)
    song = np.zeros((total, 2))
    for bar, (chord, phrase) in enumerate(zip(CHANGES, TUNE, strict=True)):
        start = bar * beats * beat

        def note(at, kind, pitch, dur, gain, pan=0):
            onset = start + at * beat + rng.uniform(-.009, .009)
            sound = instrument(kind, pitch, beat * dur)
            mix(song, onset, sound, gain * rng.uniform(.88, 1.07), pan)

        if night:
            note(0, "felt", chord[0] + 12, 3.9, .36, -.12)
            for i in range(1, 4):
                note(0, "pad", chord[i], 4.2, .082, (i - 2) * .48)
            for i, (offset, index) in enumerate([(0.08, 1), (1, 3), (1.56, 2), (2, 4)]):
                if bar % 4 == 3 and i >= 2:
                    break
                note(offset, "felt", chord[index], 2.5, .2 - .024 * i, -.31 + .15 * i)
        else:
            note(0, "bass", chord[0], 1.78, .40)
            note(2.04, "bass", chord[0] + (7 if bar % 2 == 0 else 12), 1.28, .28)
            if bar % 4 == 2:
                note(3.55, "bass", chord[0] + 7, .47, .18)
            # Alternating thumb and brushed offbeat upstrokes.
            for at, idx in [(0, 1), (.56, 3), (1.55, 4), (2, 2), (2.56, 3)]:
                note(at, "nylon", chord[idx], 1.3, .2, -.32)
            for at in ([1, 3.04] if bar % 4 != 3 else [1]):
                for i, pitch in enumerate(chord[1:4]):
                    note(at + .025 * i, "nylon", pitch, .62, .136, .31)
            if bar % 8 < 7:
                for i in range(8):
                    t = clock(.16)
                    brush = noise(t, 2900, 7200) * fade(t, .019, .12) * np.exp(-t * 15)
                    mix(song, start + beat * (i // 2 + .56 * (i % 2)), brush,
                        .017 if i % 2 else .009, .36)
                for at in (1, 3):
                    t = clock(.14)
                    tap = noise(t, 350, 1250) * np.exp(-t * 42) * fade(t, .004, .06)
                    mix(song, start + beat * at, tap, .065, -.22)
        lead = "bell" if night else "tine"
        if 8 <= bar < 12:
            lead = "felt" if night else "reed"
        slots = (0, .52, 1.5, 2.06) if night else (0, .57, 1.55, 2.56)
        for i, pitch in enumerate(phrase):
            if pitch and not (night and i == 1 and bar % 2):
                note(slots[i], lead, pitch, 2.05 if night else 1.18,
                     (.18 if night else .35) * (1, .62, .84, .68)[i], .07)
        if bar in (3, 7, 11, 15, 19, 23):
            for i in range(3):
                note(1 + .49 * i, "felt" if night else "bell",
                     chord[4 - i] + 12, 1.77, .097, .42)
    # A short diffuse room with independent reflections on each side.
    t = clock(1.55 if night else .8)
    mono = song.mean(axis=1)
    for channel in range(2):
        ir = noise(t, 180, 5700) * np.exp(-t * (4.5 if night else 8.5))
        ir *= fade(t, .04, .1)
        ir /= np.linalg.norm(ir)
        wet = fftconvolve(mono, ir)
        wet[: len(ir) - 1] += wet[total:]
        song[:, channel] += wet[:total] * (.22 if night else .135)
    song = np.tanh(song)
    song *= (.076 if night else .092) / np.sqrt(np.mean(song**2))
    assert abs(song).max() < .95
    sf.write(OUT / ("moon.ogg" if night else "sun.ogg"), song, RATE, subtype="VORBIS")


def swoop(duration, a, b, decay=4, grit=0):
    t = clock(duration)
    f = b + (a - b) * np.exp(-t * 5 / duration)
    p = TAU * np.cumsum(f) / RATE
    x = np.sin(p) + .25 * np.sin(2.01 * p)
    if grit:
        x += grit * noise(t, 420, 3800)
    return x * fade(t, .005, duration * .37) * np.exp(-t * decay / duration)


def puppy_huff():
    # A separate seed keeps the other garden sounds identical.
    breath = np.random.default_rng(26)
    t = clock(.275)
    pitch = np.interp(t, [0, .032, .052, .068, .10, .13, .15, .20],
                      [680, 718, 673, 612, 598, 524, 394, 362])
    flutter = sosfilt(butter(2, 205, fs=RATE, output="sos"), breath.standard_normal(len(t)))
    p = TAU * np.cumsum(pitch + 125 * flutter) / RATE

    # Open briefly into a bright vowel, then let the breath outlast the note.
    vowel = np.exp(-((t - .08) / .023) ** 2)
    voice = np.sin(p) + .17 * np.sin(3 * p)
    voice += vowel * (1.1 * np.sin(2 * p) + .92 * np.sin(3 * p)
                      + .69 * np.sin(4 * p) + .2 * np.sin(5 * p))
    voice *= np.interp(t, [.014, .026, .04, .08, .122, .134, .15, .17],
                       [0, .07, .295, .14, .34, .305, .053, 0])
    air = noise(t, 430, 3500, source=breath)
    air *= .012 + .034 * vowel + .029 * np.exp(-((t - .161) / .034) ** 2)
    return (.89 * voice + air) * fade(t, .025, .125)


def effects():
    def cue(name, *layers, peak=.58):
        result = np.zeros(max(round(at * RATE) + len(x) for at, x, _ in layers))
        for at, x, gain in layers:
            start = round(at * RATE)
            result[start : start + len(x)] += x * gain
        result *= peak / abs(result).max()
        sf.write(OUT / f"{name}.wav", result, RATE, subtype="PCM_16")

    cue("bounce", (0, swoop(.235, 253, 104, grit=.065), 1),
        (.006, swoop(.12, 478, 312, grit=.18), .25))
    # Keep the tap first. Lower the peak to match the original tap's loudness.
    cue("paw", (0, swoop(.21, 298, 156, grit=.18), 1),
        (.062, swoop(.25, 422, 631, grit=.04), .44),
        (.037, puppy_huff(), 1), peak=.465)
    cue("wood", (0, swoop(.11, 306, 213, grit=.35), .67),
        (.005, instrument("tine", 74, .34), .82))
    cue("tumble", *[(at, swoop(.16, f * 1.4, f, grit=.18), gain)
                    for at, f, gain in [(0, 310, 1), (.095, 243, .82),
                                       (.175, 166, .9), (.266, 198, .55)]])
    t = clock(.48)
    water = noise(t, 1100, 5100) * fade(t, .039, .4) * np.exp(-6 * t)
    cue("splash", (0, water, .32), *[
        (at, swoop(.125, f, 1.81 * f, decay=1.65), gain)
        for at, f, gain in [(.015, 244, 1), (.096, 462, .62), (.153, 346, .65),
                            (.318, 588, .48), (.47, 420, .32)]])
    cue("wings", *[(i * .094, instrument("bell", p, .61), g)
                   for i, (p, g) in enumerate([(78, .55), (81, .95), (86, .5)])])
    cue("step", (0, swoop(.16, 195, 113, grit=.11), 1),
        (.018, instrument("tine", 69, .22), .64))


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    score(False)
    score(True)
    effects()
