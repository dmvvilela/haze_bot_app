# Haze voice studio

This Mac-only tool uses Qwen3-TTS VoiceDesign to generate candidate character
voices. Its Python environment, model cache, and audition WAV files are not
part of the Flutter application.

## Setup

```sh
./tool/setup_voice_studio.sh
```

The first generation downloads the public VoiceDesign model to the standard
Hugging Face cache in `~/.cache/huggingface`. The generator uses the active HF
CLI login when valid and falls back to anonymous access for this public model
when the configured credential has expired. Refresh a rejected login with
`hf auth login --force`.

## Generate auditions

Generate every configured voice and line:

```sh
.voice-studio/bin/python tool/generate_haze_voices.py
```

Generate a single combination while iterating:

```sh
.voice-studio/bin/python tool/generate_haze_voices.py \
  --variant pocket_gremlin \
  --line hello
```

Pass `--variant` more than once to audition several selected personas without
reloading the model between them.

For Brazilian Portuguese, generate native `pt-BR` references first. This is
important because Qwen exposes only a generic `Portuguese` language token; an
English reference may drift toward European Portuguese:

```sh
.voice-studio/bin/python tool/generate_haze_voices.py \
  --locale pt-BR --line hello
```

Edit `tool/haze_voice_design.json` to change personas and audition lines.
Generated files appear under `tool/voice_output/` and remain ignored by Git
until a final voice pack is deliberately copied into app assets.

## Chat, stories and emotional replies

Generate production candidates locally on Apple silicon using the synthetic
Bright Circuit greetings in `assets/voices/haze/male_bright_circuit/`. The
English and Brazilian Portuguese recordings each have their own reference.
Use a separate Python environment with `mlx-audio==0.5.0`, NumPy, SoundFile
and SciPy. Point `QWEN_MODEL` to a local snapshot of
[Qwen3-TTS Base 1.7B 4-bit](https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-4bit/tree/37e955a1deb861c088ae5f3a67043185f3d1a60c).
Only the reviewed audio and playback indexes ship in the app.

```sh
HF_HUB_OFFLINE=1 python tool/render_voice_takes.py --model "$QWEN_MODEL" --only en-hello_1 pt-hello_1
python tool/build_chat_voice.py --only en-hello_1 pt-hello_1
python tool/generate_chat_sounds.py
flutter test test/chat_samples_test.dart
```

Omit `--only` to generate missing takes for both chat and the full reader.
The renderer skips existing files. Use a new `--takes` directory to compare
different seeds, listen to each new line and trim stray noises before mastering.
SoX is required for mastering, and FFmpeg for the full reader. The older
`audition_hybrid_voice.py` experiment is only used for its mixing function.
No OmniVoice generation is required.

Each row of `tool/chat_phrases.json` pairs English and Brazilian Portuguese.
Each familiar message has four variations. The app leaves at least two
wordless replies between phrases. Generated chat replies use wordless sounds
only, with the complete answer available on demand. Quiet and space stay
silent. The five variations of each robot sound are composed in
`generate_chat_sounds.py` and shared by both languages.

## Package a story or a reaction

The app ships a bilingual synthetic Bright Circuit pack. Each locale's
`assets/voices/hybrid/<language>/index.json` is the script and playback index.
The complete text, including every choice, must match the reader exactly.
Only the reader, Haze's familiar replies and the face buttons use these clips.
A request for quiet or space has no clip. Cards always use the device voice.

1. Add or update the entry's `text` and optional `prompt`. Run
   `render_voice_takes.py` with the relevant take IDs, such as `pt-pingo_theirTurn`
   and `pt-pingo_theirTurn-prompt`. Adjust pronunciation only in the synthesis
   input. Keep the on-screen text intact.
2. Listen for a consistent speaker, complete words, gentle pacing and correct
   names, then save the approved WAVs under `tool/voice_output/takes/` as
   `<language>-<key>.wav` and, for prompts, `<language>-<key>-prompt.wav`.
   Reuse a prompt take when choices repeat. The studio takes stay local.
3. With SoX and FFmpeg installed, run the command below. Omit both filters
   to rebuild all clips when the entire set of takes is present.

```sh
.voice-studio/bin/python tool/build_hybrid_voice.py --language pt --only pingo_theirTurn reply_sad
flutter test test/hybrid_voice_pack_test.dart
```

Each page is one interruptible MP3. The builder decodes the file to verify it
and store a short mouth movement track in the index. Review the final MP3
before committing it with its index. A recording never includes a player’s
name, speech, card text or conversation history.

## Compare robotic sound treatments

Use the existing voice-studio environment plus `ffmpeg` to render three
sound sketches from the same bundled recording:

```sh
.voice-studio/bin/python tool/audition_robot_voices.py
```

The output is in `tool/voice_output/robot_auditions/`: an unprocessed reference,
a soft sci-fi blend, a musical vocoder, and a retro robot. All four use the
same timing and a -21 LUFS loudness target. A manifest records the source,
duration, and output peaks. These are offline auditions, not a mobile runtime
implementation or an approved replacement for the app's voice.

To compare Brazilian Portuguese with the same processing:

```sh
.voice-studio/bin/python tool/audition_robot_voices.py \
  --source assets/voices/haze/compact_wit/pt/hello.wav \
  --output tool/voice_output/robot_auditions_pt
```

## Audition lighter character voices

For lighter character sketches generated from fresh macOS system speech:

```sh
.voice-studio/bin/python tool/audition_cute_voices.py \
  --text "Oh! There you are. I saved you a little spot next to me."
```

This writes two gently pitched, lightly synthetic variants to
`tool/voice_output/cute_auditions/`. It requires permission to use macOS speech
services. These auditions use arbitrary input text, but their processing still
serves as a sound reference rather than the mobile runtime itself.

The approved first sketch is implemented in `lib/services/tiny_companion_voice.dart`:
a 2.5-semitone pitch lift with duration-preserving overlap-add, plus a 12% synthetic
layer. `RobotVoiceService` runs it in a background isolate after TTS synthesis,
and computes the mouth envelope from the resulting audio. Tiny Companion mode
uses generated speech for both reactions and conversations. The portable DSP
uses different filters from the Python audition, so listen to the in-app preview
when judging the final sound; installed system voices can also vary by device.

## Freeze consistent voice packs

VoiceDesign may invent a slightly different speaker on every call. Once an
audition is approved, use it as a reference for Qwen's Base clone model:

```sh
.voice-studio/bin/python tool/freeze_haze_voice_packs.py
```

Generate the same frozen identities speaking Brazilian Portuguese:

```sh
.voice-studio/bin/python tool/freeze_haze_voice_packs.py --locale pt-BR
```

The Portuguese freeze uses the Brazilian reference generated in the previous
step, preserving both the character identity and Brazilian pronunciation.

While iterating, generate only selected content:

```sh
.voice-studio/bin/python tool/freeze_haze_voice_packs.py \
  --voice compact_wit --line happy
```
