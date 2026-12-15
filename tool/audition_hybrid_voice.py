"""Audition two situations with the app's synthetic Bright Circuit voice.

The production pack reuses this mastering step. Models stay in the studio.
Requires a local OmniVoice installation, cached weights and SoX.
"""

import argparse
import json
import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
SOUNDS = ROOT / "assets/sounds"
RATE = 24000

# Keep the story and conversational samples separate. The child can always
# interrupt either. Never use a child's speech or card text as a reference.
LINES = {
    "en": {
        "pingo": "You’re ready. Is Pingo? He looks away from the ball.",
        "comfort": "I’m here. You can tell me about it if you want.",
    },
    "pt": {
        "pingo": "Você já quer voltar. E o Pingo? Ele desviou o olhar da bola.",
        "comfort": "Estou aqui. Se quiser, pode me contar.",
    },
}


def synthesize(directory):
    os.environ["HF_HUB_OFFLINE"] = "1"
    import torch
    from omnivoice import OmniVoice
    from omnivoice.utils.dtype import tts_dtype_name

    device = "mps" if torch.backends.mps.is_available() else "cpu"
    model = OmniVoice.from_pretrained(
        "k2-fsa/OmniVoice",
        device_map=device,
        dtype=getattr(torch, tts_dtype_name(device)),
    )
    design = json.loads((ROOT / "tool/haze_voice_design.json").read_text())
    for language, lines in LINES.items():
        reference = ROOT / "assets/voices/haze/male_bright_circuit"
        if language == "pt":
            reference /= "pt"
        transcript = design["portuguese_lines" if language == "pt" else "lines"][
            "hello"
        ]
        for key, line in lines.items():
            print(language, key, flush=True)
            # The first Portuguese comfort take changed register mid-sentence.
            seed, speed = (
                (10, 0.94) if (language, key) == ("pt", "comfort") else (318, 0.98)
            )
            torch.manual_seed(seed)
            samples = model.generate(
                text=line,
                language=language,
                ref_audio=str(reference / "hello.wav"),
                ref_text=transcript,
                speed=speed,
                num_step=24,
            )
            sf.write(
                directory / f"{language}-{key}-raw.wav",
                samples[0].squeeze().cpu().float().numpy(),
                model.sampling_rate,
            )


def read(path, *effects):
    command = [
        "sox",
        "-R",
        str(path),
        "-r",
        str(RATE),
        "-c",
        "1",
        "-t",
        "f32",
        "-",
        *effects,
    ]
    return np.frombuffer(subprocess.check_output(command), dtype="<f4")


def character(raw, cents):
    # Keep consonants clear. Add a faint pulse and the two short reflections
    # used by generate_character_sounds.py so speech and hum share a timbre.
    voice = read(raw, "gain", "-6", "pitch", str(cents), "highpass", "85")
    t = np.arange(len(voice)) / RATE
    voiced = voice * (0.93 + 0.07 * np.cos(2 * np.pi * 48 * t))
    echoed = voiced.copy()
    for delay, gain in [(843, 0.054), (1572, 0.028)]:
        echoed[delay:] += voiced[:-delay] * gain
    return echoed * (0.36 / max(1e-6, np.max(np.abs(echoed))))


def mix(directory, cents):
    for language, prompts in LINES.items():
        lines = {
            key: character(directory / f"{language}-{key}-raw.wav", cents)
            for key in prompts
        }

        excerpts = [
            read(SOUNDS / "ponder.wav"),
            np.zeros(int(0.17 * RATE)),
            lines["pingo"],
            np.zeros(int(0.95 * RATE)),
            lines["comfort"],
            np.zeros(int(0.21 * RATE)),
            read(SOUNDS / "hum.wav"),
        ]
        sf.write(directory / f"haze-{language}.wav", np.concatenate(excerpts), RATE)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output", type=Path, default=ROOT / "tool/voice_output/hybrid"
    )
    parser.add_argument("--mix-only", action="store_true")
    parser.add_argument("--cents", type=int, default=160)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    if not args.mix_only:
        synthesize(args.output)
    mix(args.output, args.cents)
