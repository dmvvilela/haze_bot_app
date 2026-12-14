# Haze app icons

Mint is the default launcher icon for iPhone, iPad and Android. The shared
artwork in [haze.svg](haze.svg) includes both background gradients.

| Mint | Midnight |
| --- | --- |
| <img src="mint.png" width="120" alt="Mint"> | <img src="midnight.png" width="120" alt="Midnight"> |

Both PNGs are 1024 × 1024. Midnight is saved here for a future icon picker
and stays out of the mobile bundles. [google-play.png](google-play.png)
is the separate 512 × 512 Mint listing asset for manual upload.

## Regeneration

Run from the Flutter project root with Node 24 and Flutter dependencies installed.
The generated icons are checked in, so normal builds can skip this step.

```sh
tools_dir="$(mktemp -d)"
npm install --prefix "$tools_dir" --no-package-lock --no-save sharp@0.35.5
NODE_PATH="$tools_dir/node_modules" node release/icons/render.cjs
dart run icons_launcher:create
```

The Node script renders both masters, the Play image and the Android
foreground, round and legacy resources. If the Mint gradient changes,
update [the Android adaptive background](../../android/app/src/main/res/drawable/ic_launcher_background.xml)
to match. The Dart command generates the iOS and iPadOS asset catalog from Mint.
