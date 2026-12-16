"""Generate candidate Haze WAVs on Apple silicon from a local Qwen3-TTS snapshot."""

import argparse
import json
import shutil
from pathlib import Path

from build_chat_voice import ROOT, phrases


def lines(language):
    yield from phrases(language)
    index = ROOT / "assets/voices/hybrid" / language / "index.json"
    for key, entry in json.loads(index.read_text()).items():
        yield key, entry["text"]
        if "prompt" in entry:
            yield f"{key}-prompt", entry["prompt"]


def pronunciation(text, language):
    if language == "pt":
        return (text.replace("Haze", "Reize")
                .replace("Quer uma pausa?", "Quer... uma pausa?")
                .replace("bochechas", "bochêchas")
                .replace("Zíííp!", "Zípe!")
                .replace("Um gole", "Um góle")
                .replace("Croc!", "Cróc!")
                .replace("Poc!", "Póc!"))
    return text.replace("bows", "boughs").replace("Ziiiip!", "Zip!")


def render(args):
    import mlx.core as mx
    import numpy as np
    import soundfile as sf
    from mlx_audio.tts.utils import load_model

    design = json.loads(Path(__file__).with_name("haze_voice_design.json").read_text())
    source = ROOT / "assets/voices/haze/male_bright_circuit"
    model = load_model(str(args.model.resolve(strict=True)))
    args.takes.mkdir(parents=True, exist_ok=True)
    for language, lang_code in (("en", "english"), ("pt", "portuguese")):
        pt = language == "pt"
        reference = (source / "pt" if pt else source) / "hello.wav"
        transcript = design["portuguese_lines" if pt else "lines"]["hello"]
        pending = {}
        for key, line in lines(language):
            name = f"{language}-{key}"
            dest = args.takes / f"{name}.wav"
            if not dest.exists() and (not args.only or name in args.only):
                pending.setdefault(line, []).append(dest)

        ordered = sorted(pending, key=len)
        for start in range(0, len(ordered), args.batch):
            batch = ordered[start:start + args.batch]
            texts = [pronunciation(line, language) for line in batch]
            mx.random.seed(args.seed + start)
            for result in model.batch_generate(
                texts=texts, ref_audio=str(reference), ref_text=transcript,
                lang_code=lang_code, max_tokens=max(52, max(map(len, texts)) * 2),
                temperature=args.temperature, top_p=0.9,
            ):
                line = batch[result.sequence_idx]
                path, *duplicates = pending[line]
                sf.write(path, np.array(result.audio).flatten(), result.sample_rate)
                for extra in duplicates:
                    shutil.copyfile(path, extra)
                print(path.name, line)
            mx.clear_cache()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True, help="Local MLX snapshot")
    parser.add_argument("--takes", type=Path, default=ROOT / "tool/voice_output/takes")
    parser.add_argument("--only", nargs="+", help="Take IDs, e.g. en-sad_1 pt-pingo_meeting")
    parser.add_argument("--seed", type=int, default=46)
    parser.add_argument("--temperature", type=float, default=0.73)
    parser.add_argument("--batch", type=int, default=8)
    render(parser.parse_args())
