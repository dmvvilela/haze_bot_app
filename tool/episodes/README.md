# Little Adventures renderer

Render a vertical Haze Bot episode from a JSON shot list. The renderer uses the app's Flutter painters, face animation, Teddy gestures and contact sounds. It draws a clean stage once and uses FFmpeg to add the same score and a separate set of titles to each language. It runs locally without an emulator or a generation service.

## Render an episode

Run these commands from the app root. Use the project's Flutter and Dart SDKs and FFmpeg with libx264 and AAC. The default lettering uses Arial Rounded Bold on macOS. On another machine pass `--font=/path/to/rounded-bold.ttf` with support for Brazilian Portuguese.

```sh
flutter pub get
dart run tool/render_episode.dart tool/episodes/Haze-Bot-02-The-Great-Teddy-Robbery.json --draft
dart run tool/render_episode.dart tool/episodes/Haze-Bot-02-The-Great-Teddy-Robbery.json
dart run tool/render_episode.dart tool/episodes/Haze-Bot-03-The-Architect.json
dart run tool/render_episode.dart tool/episodes/Haze-Bot-04-What-Does-This-Button-Do.json
```

Each render writes English and Brazilian Portuguese MP4s to `build/episodes/`. Use `--language=pt-BR` or `--language=en` for just one cut. Use `--out=directory` to change the destination. The draft is 360 × 640. Final videos are 1080 × 1920. Both use 30 fps and stereo audio at 48 kHz. Repeating the command replaces the matching outputs after the requested cuts finish encoding. Temporary PNGs live under the destination during the render.

## Write an episode

Copy the [Teddy shot list](Haze-Bot-02-The-Great-Teddy-Robbery.json) to a new JSON file. Its filename becomes the output prefix. Start with the beats in the [bilingual scripts](../../docs/haze-bot-shorts.md). For example, this five-second test follows Haze's reaction to a butterfly in the moonlit garden.

```json
{
  "night": true,
  "shots": [
    { "action": "butterfly", "from": 1, "seconds": 5, "follow": "face", "camera": [0, -16, 206] }
  ],
  "titles": [
    { "in": 1.1, "out": 2.6, "style": "say", "en": "A button!", "pt-BR": "Um botão!" }
  ],
  "sounds": [
    { "at": 1.25, "clip": "curious_1" }
  ]
}
```

### Direct the shots

The edit plays `shots` in order. Each starts a fresh take of an app action. Duration is rounded to the nearest frame. Start and end times within the action use the garden clock.

| Field | Meaning |
| --- | --- |
| `action` | A WorldMoment name. Choose watch, fetch, butterfly, hug, dance, duck, nap, blocks, ride, chase or fishing. Only fetch includes the ball. |
| `seconds` | Length on the finished timeline, including any freeze. |
| `from`, `to` | Start at this age in the action, default zero. Leave out `to` for real time or supply an end age to slow down or speed up the take. Keep both inside the action. |
| `hold` | Seconds spent holding the final frame. Leave at least one frame of motion. |
| `camera` | Three numbers for center X, center Y and visible width on a 500 × 520 garden. Widths up to 292.5 fit. A smaller width gives a closer shot. |
| `follow` | By default the camera uses garden coordinates. Choose face, feet, bear, dog, ball, butterfly, duck, tower or bobber to measure X and Y from that subject. The dog's anchor is at paw level. |
| `pan` | Optional final camera in the same coordinates. The camera eases between the two and stays inside the garden. |
| `carryTo` | Lift Teddy at the chosen starting age and move him along an arc to pingo, haze, swing or lawn. Follow this shot with chase, hug, ride or watch to show what happens on release. |
| `pingo`, `dogShift` | Use false for an isolated reaction without Pingo or give him a horizontal offset in garden units. |
| `button` | In a butterfly shot, light up the spot between Haze's eyes. The light sinks away as the butterfly lands and comes back after the sneeze. |
| `contacts` | Set false to silence automatic action effects during a replay. |

### Add the joke and the score

Use absolute **episode seconds** for both lists. A title starts on `in` and disappears on `out`. Give each line `en` and `pt-BR` text. Use `\n` for a deliberate line break. The styles are `say`, `shout`, `bubble`, `rewind`, `stamp` and `brand`. Only `brand` omits the two strings. Set `y` as a fraction of frame height and move the bubble's `tail` from −1 to 1. Check long lines in both languages with a draft.

Set `night` to true for the moon theme. Set `music` to a linear gain or zero for silence. Each entry in `sounds` needs `at` and the `clip` filename without the WAV extension. The renderer searches `assets/sounds/world`, `assets/voices/chat` and `tool/shorts/sounds` in that order. Optional `gain` changes volume and `rate` changes speed and pitch together. Let the stage handle sounds at actual contact, including the four footsteps. Use the extra cues for reactions and edits.

Keep sounds made just for the Shorts in `tool/shorts/sounds` so they stay out of the app bundle. The checked-in `inhale` and `sneeze` use Haze's existing hum synthesizer. To remake them, run `python3 tool/generate_episode_sounds.py` with NumPy, SciPy and SoundFile.

To leave room for a sound effect or a silent beat, add `"musicBreaks": [[4.44, 5.7]]` at the top level. Each pair gives the start and end of silence in episode seconds. The music fades down over the preceding 80 ms and back up over the next 150 ms, keeping its place in the song. Voices and contact sounds continue.
