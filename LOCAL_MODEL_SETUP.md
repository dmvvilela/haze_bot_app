# Haze’s on-device models

Haze handles familiar English and Brazilian Portuguese messages locally. The Talk shortcuts use the same route as typing. For other messages, Aurea reads local cues and Gemma 3 1B IT generates a reply in one pass after opt-in. LiteRT-LM loads the 584,417,280-byte int4 bundle. The phone synthesizes the voice. The speaker button in Talk controls spoken replies independently of sound effects. Quiet gives a silent response.

The four Talk shortcuts stay available while the model downloads or answers. Choosing one replaces the pending reply immediately. Any download continues in the background. Haze ignores an interrupted answer and keeps the new exchange as context.

## Model distribution

The default download uses an immutable revision of a public Hugging Face redistribution. On native platforms Haze checks the size and upstream SHA-256 before opening a new download. Subsequent launches reuse the verified file. The expected SHA-256 is `1325ae366d31950f137c9c357b9fa89448b176d76998180c08ceaca78bba98be`. A legacy MediaPipe `.task` file requires a new LiteRT-LM download. [Upstream model and terms](https://huggingface.co/litert-community/Gemma3-1B-IT) · [Pinned download source](https://huggingface.co/MiCkSoftware/Gemma3-1B-IT-LiteRT/tree/e508041913dc52b6f5be33fc693bf0abf04659ac)

To use your own static host, fetch the same upstream file using `tool/fetch_model.sh`, then build with `--dart-define=HAZE_MODEL_URL=https://your-host/gemma3-1b-it-int4.litertlm`. The fetch script can use a local Hugging Face read token. The mobile app needs only the public URL. Host credentials and the local `.env` file stay on the build machine.

The LiteRT inference engine supports 64-bit ARM Android devices running Android 11 or newer. Older phones can still use Haze’s built-in interactions. On iOS the app uses its existing iOS 16 deployment target and CocoaPods configuration for voice playback.

## Offline voice experiment

`tool/litert_device_probe.dart` is a separate Flutter entry point for a physical phone. It deliberately runs both model appraisal and generation, even for familiar messages, to compare the models using the same recordings across phones. Its timings measure this two-pass baseline. The regular app downloads only Gemma 3.

Use a separate development app identifier when a store copy of Haze is installed. Stage the following files in the test app’s documents directory (`app_flutter` on Android and `Documents` on iOS).

| File | Contents |
| --- | --- |
| `gemma3-1b-it-int4.litertlm` | The verified Gemma 3 bundle above. |
| `gemma-4-E2B-it.litertlm` | The generic 2,588,147,712-byte mobile bundle, SHA-256 `181938105e0eefd105961417e8da75903eacda102c4fce9ce90f50b97139a63c`. [E2B model](https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/tree/2e12bfd869b2962984f97a1f2a26807316d534cc) |
| `en.wav` | “I am tired. Can you stay with me for a bit?” |
| `pt.wav` | “Tô cansado. Fica comigo um pouco?” |

Use mono 16 kHz PCM WAVs. Launch with `flutter run --profile -d DEVICE -t tool/litert_device_probe.dart`. To exercise a fresh network install of the small model, put its URL in `model-url.txt` in the same directory. The offline test reads the staged bundles directly. The probe appends transcripts, replies, timings and playback results to `haze-probe.jsonl` in that directory. Speech-file readiness measures the time until a complete synthesized reply is available to the robot voice player. Playback completion includes the duration of the spoken reply.

### Motorola Edge 40 Neo, Android 15, December 3, 2026

The test app ran on CPU with Android’s internet permission removed. Gemma 3 received typed text. E2B received a prerecorded, synthetic WAV, transcribed it locally, then used the same Aurea and speech pipeline. The times below run from input ready to the first nonzero playback level reported by Haze’s robot voice player, with the model already loaded. Each cell represents one turn.

| Model and input | English playback start | Portuguese playback start |
| --- | ---: | ---: |
| Gemma 3 1B, text | 15.0 s | 16.5 s |
| Gemma 4 E2B, recorded speech | 21.2 s | 16.3 s |

E2B transcribed the English request in 6.2 seconds and the Portuguese request in 3.4 seconds. Both transcripts preserved the spoken words. The Portuguese punctuation differed. E2B recognized the request for company in both languages. Gemma 3 offered company in its reply but rated the same messages as a threat and missed the connection cue in Aurea. A separate test in Haze’s Talk screen verified that Gemma 3 could greet a pet by name after an ordinary typed request. Live microphone capture and iPhone inference still need device verification.
