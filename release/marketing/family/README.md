# Haze 3.0 store previews

The 34 exports cover the check-in, communication board, Teddy, Kids mode and
stories, plus the weekly planner on Apple devices. The planner is labeled
as a subscription. English and Brazilian Portuguese copy is in the renderer.
The [build 8 submission](../../releases/3.0.0.json) used these exports in both stores.

| Format | English | Português |
|---|---|---|
| iPhone 1320 × 2868 | [Preview](preview-iphone69-en-US.jpg) | [Prévia](preview-iphone69-pt-BR.jpg) |
| iPad 2048 × 2732 | [Preview](preview-ipad13-en-US.jpg) | [Prévia](preview-ipad13-pt-BR.jpg) |
| Android 1080 × 1920 | [Preview](preview-android-en-US.jpg) | [Prévia](preview-android-pt-BR.jpg) |

## Sources

The iOS captures come from the iPhone 17 Pro Max and iPad Air 13-inch
simulators. The integration scenario uses a test store for approved prices
and access, with no payment. Run it only on a disposable simulator.
It saves a sample Monday routine. Replace DEVICE with iphone69 or ipad13.

```sh
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/family_preview_test.dart \
  -d "$SIMULATOR_ID" --dart-define=SHOT_DEVICE=DEVICE
```

The driver writes to `build/family-preview/<locale>/<device>`.
The raw source order for the layouts is 07_day, 04_board, 03_teddy,
02_kids, 08_stories and 05_edit. The subscription review screenshots
are separate in [products](../../products/haze-family).

Android captures come from release bundle 8 installed as local splits
on a fresh Pixel 8 emulator. Enter Kids mode and visit each of the five
screens. Change language in Settings before the second run. No real family
data or payment account is used.

## Render

With Puppeteer 24 in the Node module search path and Chrome installed,
run the following from the project root. Set `CHROME_PATH` if using a
standalone browser installation. The renderer uses the checked-in captures
and Inter fonts from the [Aurea source](../aurea/source/fonts/Inter-OFL.txt).

```sh
node release/marketing/family/render.cjs
```
