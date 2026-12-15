"""Master reviewed Bright Circuit microphrases as short mono WAVs."""

import argparse
import json
from math import gcd
from pathlib import Path

import soundfile as sf
from scipy.signal import resample_poly

from build_hybrid_voice import RATE, ROOT, master


def phrases(language):
    script = json.loads(Path(__file__).with_name("chat_phrases.json").read_text())
    column = ("en", "pt").index(language)
    for name, lines in script.items():
        if len(lines) != 4:
            raise ValueError(f"Expected four variations for {name}")
        for i, pair in enumerate(lines, 1):
            yield f"{name}_{i}", pair[column]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--takes", type=Path, default=ROOT / "tool/voice_output/takes")
    parser.add_argument("--only", nargs="+", help="Take IDs, e.g. pt-sad_1")
    args = parser.parse_args()
    rate = 16000
    divisor = gcd(rate, RATE)
    for language in ("en", "pt"):
        target = ROOT / "assets/voices/chat" / language
        target.mkdir(parents=True, exist_ok=True)
        for key, _ in phrases(language):
            name = f"{language}-{key}"
            if args.only and name not in args.only:
                continue
            samples = master(args.takes / f"{name}.wav")
            mono = resample_poly(samples * 0.85, rate // divisor, RATE // divisor)
            if len(mono) > 3 * rate:
                raise ValueError(f"Check duration for {name}")
            sf.write(target / f"{key}.wav", mono, rate, subtype="PCM_16")


if __name__ == "__main__":
    main()
