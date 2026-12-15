"""Master reviewed Haze takes as interruptible, metered pages and replies."""

import argparse
import base64
import json
import subprocess
from pathlib import Path

import numpy as np
from audition_hybrid_voice import RATE, ROOT, character

PACKS = ROOT / "assets/voices/hybrid"
WINDOW = RATE * 30 // 1000  # RobotVoiceService._envelopeWindowMs


def master(path):
    samples = character(path, 160)
    # Keep breaths, trim excess studio silence after matching peaks.
    active = np.flatnonzero(abs(samples) > 0.003)
    if len(active) < RATE // 50 or not np.all(np.isfinite(samples)):
        raise ValueError(f"Invalid take {path}")
    start = max(0, active[0] - RATE // 20)
    end = active[-1] + RATE // 10
    return samples[start:end]


def encode(path, samples):
    subprocess.run(
        [
            "ffmpeg",
            "-loglevel",
            "error",
            "-y",
            "-f",
            "f32le",
            "-ar",
            str(RATE),
            "-ac",
            "1",
            "-i",
            "pipe:0",
            "-map_metadata",
            "-1",
            "-c:a",
            "libmp3lame",
            "-b:a",
            "64k",
            str(path),
        ],
        input=samples.astype("<f4").tobytes(),
        check=True,
    )
    # Check that each packaged file decodes. Store the mouth animation in
    # 30 ms windows so the app never has to decode a second copy to PCM.
    pcm = np.frombuffer(
        subprocess.check_output(
            [
                "ffmpeg",
                "-loglevel",
                "error",
                "-xerror",
                "-i",
                str(path),
                "-f",
                "f32le",
                "pipe:1",
            ]
        ),
        dtype="<f4",
    )
    if abs(len(pcm) - len(samples)) > WINDOW or np.max(abs(pcm)) < 0.1:
        raise ValueError(f"Check encoded speech in {path}")
    frames = np.pad(pcm, (0, -len(pcm) % WINDOW)).reshape(-1, WINDOW)
    rms = np.sqrt(np.mean(frames**2, axis=1))
    levels = np.round(255 * rms / rms.max()).astype(np.uint8)
    return base64.b64encode(levels).decode()


def build(language, takes, only):
    folder = PACKS / language
    index = folder / "index.json"
    entries = json.loads(index.read_text())
    for key, entry in entries.items():
        if only and key not in only:
            continue
        prefix = f"{language}-{key}"
        samples = master(takes / f"{prefix}.wav")
        if entry.get("prompt"):
            prompt = master(takes / f"{prefix}-prompt.wav")
            samples = np.concatenate([samples, np.zeros(int(RATE * 0.38)), prompt])
        entry["levels"] = encode(folder / f"{key}.mp3", samples)
    index.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--takes", type=Path, default=ROOT / "tool/voice_output/takes")
    parser.add_argument("--language", choices=["en", "pt"])
    parser.add_argument("--only", nargs="+")
    args = parser.parse_args()
    for lang in [args.language] if args.language else ["en", "pt"]:
        build(lang, args.takes, args.only)
