# Haze app icons

Mint is the default launcher icon for iPhone, iPad and Android. The shared
artwork in [haze.svg](haze.svg) includes both background gradients.

| Mint | Midnight |
| --- | --- |
| <img src="mint.png" width="120" alt="Mint"> | <img src="midnight.png" width="120" alt="Midnight"> |

Both PNGs are 1024 × 1024. Open **More → Settings → App icon** to choose
either design for free. The picker reads the device's selection each time
it opens. iOS applies the choice immediately. Android waits until Haze
leaves the foreground so that switching launcher entries cannot interrupt
an activity. Choosing the original icon before leaving cancels the change.
[google-play.png](google-play.png) is the separate 512 × 512
Mint listing asset for manual upload.

## Regeneration

Run from the Flutter project root with Node 24 and Flutter dependencies installed.
The generated icons are checked in, so normal builds can skip this step.

```sh
tools_dir="$(mktemp -d)"
npm install --prefix "$tools_dir" --no-package-lock --no-save sharp@0.35.5
NODE_PATH="$tools_dir/node_modules" node release/icons/render.cjs
dart run icons_launcher:create
```

The Node script renders the masters, settings previews, Play image, iOS
Midnight asset and Android foreground, round and legacy resources. If a
gradient changes, update the corresponding Android adaptive background in
[`res/drawable`](../../android/app/src/main/res/drawable). The Dart command
generates the primary iOS and iPadOS asset catalog from Mint.

## Testing an update

Install over a previous build and launch from the existing Mint icon.
Select Midnight, leave the app, relaunch from Midnight and check the
selection in Settings. Repeat for Mint. On Android, verify that only one
launcher entry appears after each change. The original `.MainActivity`
component is now the Mint launcher alias. Both aliases open `.HazeActivity`.
