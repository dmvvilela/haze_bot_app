# Haze's sound library

The five wordless expressions use rounded pitch glides, soft chimes and
a breathy attack. Regenerate them in the [voice studio](../../tool/VOICE_STUDIO.md)
environment with NumPy, SciPy and SoundFile. The other cues use the standard
Python library.

```bash
python3 tool/generate_sounds.py
.voice-studio/bin/python tool/generate_character_sounds.py
```

Played through `SoundService` (`lib/services/sound_service.dart`) via the
`HazeSound` enum. Respects the "Sound effects" toggle in Settings.

## Catalog

| Sound | Feels like | Use it for | Currently wired to |
|---|---|---|---|
| `greet` | hello | greeting | waking up, happy face, Pingo |
| `ponder` | questioning hum | uncertainty | confused face, shake, Pingo |
| `aha` | realization | noticing something | surprise, wink, Pingo |
| `giggle` | three little laughs | shared play | excitement, tickles, Pingo |
| `hum` | gentle exhale | settling | cuddle, quiet faces, Pingo |
| `turn` | quiet rising note | a voluntary action | story endings and demonstrations |
| `softWin` | two soft notes | a completed step | My Day |
| `snuggle` | a warm hum | hug | Teddy |
| `poke` | quick happy blip | acknowledging a touch | Lab |
| `correct` | "ding-ding!" | success, right answer | feelings game correct pick |
| `wrong` | soft double-boop | gentle "not quite" (never harsh) | feelings game wrong pick |
| `win` | rising arpeggio | milestones, celebrations | game streak of 5 |
| `proud` | satisfied "mm-HMM!" | quiet pride, small milestones | game streak of 3 |
| `hello` | R2D2 warble | greetings, session start | opening the feelings game |
| `sing` | little melody 🎵 | pure charm, easter eggs | long-pressing the face |
| `laugh` | staccato giggle | jokes, funny moments | *(free)* |
| `curious` | rising "hmm?" | discovering something new | *(free)* |
| `sad` | falling whimper | sad moments, goodbyes | *(free)* |
| `sleep` | descending purr | entering sleep mode, goodnight | *(free)* |
| `chime` | soft two-tone bell | timers, notifications | timer completion |
| `startup` | power-on sweep | app launch, waking up | *(free)* |

## Guidelines

- **Sounds confirm, they don't announce.** Play them in response to something
  the user (or a timer) did — never on a loop or on passive state changes,
  or the robot becomes a noisy toy.
- **Failure sounds must be softer than success sounds.** `wrong` is quiet and
  round on purpose — kids play the feelings game.
- **One sound per event.** If speech (TTS) will say something, a chirp right
  before it is fine; two chirps back-to-back is mush.
- **Keep new sounds under ~1.5s** (only `sing` gets to be long — it's a
  performance, not feedback).
- **Adding one:** add a recipe to `tool/generate_sounds.py`, re-run it, add
  the name to the `HazeSound` enum. The asset name must match the enum name.

## Haze’s World

Run `python3 tool/generate_world_audio.py` to render the original score and
foley with NumPy, SciPy and SoundFile. The two 24-bar Vorbis loops share
a motif. Day uses plucked strings, a soft reed and brushed percussion in
4/4 at 88 bpm. Night recasts it in 3/4 at 66 bpm with felt keys, a celesta
and a warm sustained chord. Notes and room tails wrap around the loop.

The mono WAVs are touch feedback. A weighted bounce and paw tap follow the
ball, pitched wooden clicks follow the stack, and a rattle marks its fall.
Water, wing and footstep sounds accompany the duck, butterfly and dance.
Keep passive scenes free of effects, even with music enabled.
