// Build the approved artwork once, then derive the mobile launchers from it.
// See README.md for setup and iOS primary icon generation.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const sharp = require('sharp');

const source = fs.readFileSync(path.join(__dirname, 'haze.svg'), 'utf8');
const res = path.resolve(__dirname, '../../android/app/src/main/res');
const densities = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };

async function render() {
  const mint = path.join(__dirname, 'mint.png');
  const background = /<rect id="background"[^>]+\/>/;
  assert.match(source, background);
  await sharp(Buffer.from(source)).removeAlpha().png().toFile(mint);
  const midnight = path.join(__dirname, 'midnight.png');
  await sharp(Buffer.from(source.replace('url(#mint)', 'url(#midnight)')))
    .removeAlpha().png().toFile(midnight);
  fs.copyFileSync(midnight, path.resolve(__dirname,
    '../../ios/Runner/Assets.xcassets/Midnight.appiconset/Midnight.png'));
  await sharp(mint).resize(512).ensureAlpha().png().toFile(path.join(__dirname, 'google-play.png'));

  // Launchers mask the central 72 dp of a 108 dp adaptive layer.
  const face = Buffer.from(source.replace(background, ''));
  // Only the legacy resources have their own outer shape.
  const legacy = new Map();
  for (const [suffix, file] of [['', mint], ['_midnight', midnight]]) {
    const preview = path.resolve(__dirname, '../../assets/images', path.basename(file, '.png') + '.webp');
    await sharp(file).resize(192).webp({ lossless: true }).toFile(preview);
    for (const [shape, radius] of [['', 78], ['_round', 170]]) {
      const mask = Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024"
        viewBox="0 0 340 340"><rect width="340" height="340" rx="${radius}"/></svg>`);
      legacy.set(suffix + shape, await sharp(file).ensureAlpha()
        .composite([{ input: mask, blend: 'dest-in' }]).png().toBuffer());
    }
  }

  for (const [name, scale] of Object.entries(densities)) {
    const folder = path.join(res, 'mipmap-' + name);
    const write = (icon, image) => image.webp({ lossless: true })
      .toFile(path.join(folder, 'ic_launcher' + icon + '.webp'));
    const pad = 18 * scale;
    await write('_foreground', sharp(face).resize(72 * scale).extend({
      top: pad, bottom: pad, left: pad, right: pad, background: '#0000',
    }));

    for (const [suffix, image] of legacy) {
      await write(suffix, sharp(image).resize(48 * scale));
    }
  }
}

render().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
