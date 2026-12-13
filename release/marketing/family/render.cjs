// Render the product pages from local, untouched device captures.
// Run with Puppeteer 24 and Chrome. Only file URLs are used.
const fs = require("node:fs");
const path = require("node:path");
const { pathToFileURL } = require("node:url");
const puppeteer = require("puppeteer");
const file = (...parts) =>
  pathToFileURL(path.resolve(__dirname, ...parts)).href;
const fonts = "../aurea/source/fonts";
const pages = [
  [
    "01-day",
    "#ffcf77",
    "Start with a feeling",
    "How are you today? It’s okay to skip.",
    "Como você está?",
    "Cada um pode responder no seu tempo ou pular.",
  ],
  [
    "02-board",
    "#7ae0d8",
    "Find the right words",
    "Point to a picture to say what you need.",
    "Um jeito de se expressar",
    "Uma figura ajuda a dizer o que você precisa.",
  ],
  [
    "03-hug",
    "#f8b6c9",
    "A moment with Teddy",
    "Choose a hug or sit quietly together.",
    "Uma pausa com o Ursinho",
    "Um abraço ou um momento de silêncio juntos.",
  ],
  [
    "04-kids",
    "#bfc2fb",
    "Ready to hand over",
    "Four choices, with the shop and chat hidden.",
    "A tela nas mãos deles",
    "Quatro escolhas simples, sem loja ou conversa livre.",
  ],
  [
    "05-stories",
    "#ffbe89",
    "Read and wonder",
    "Explore how the same story can feel different.",
    "Histórias e emoções",
    "Uma história pode despertar vários sentimentos.",
  ],
  [
    "06-weekly",
    "#a8e7bf",
    "Plan different days",
    "Choose a picture routine for each day.",
    "Cada dia tem seu ritmo",
    "Escolham uma rotina visual para cada dia da semana.",
  ],
];
async function run() {
  const browser = await puppeteer.launch({
    executablePath: process.env.CHROME_PATH,
    headless: true,
    args: ["--allow-file-access-from-files"],
  });
  try {
    const page = await browser.newPage();
    await page.goto(file("raw"));
    await page.setRequestInterception(true);
    page.on("request", (r) =>
      r.url().startsWith("file:") ? r.continue() : r.abort(),
    );
    for (const [device, width, height, scale] of [
      ["iphone69", 1320, 2868, 1],
      ["ipad13", 2048, 2732, 1.03],
      ["android", 1080, 1920, 0.74],
    ]) {
      await page.setViewport({ width, height });
      for (const lang of ["en-US", "pt-BR"]) {
        const output = path.resolve(__dirname, "exports", device, lang);
        const captures = [];
        fs.mkdirSync(output, { recursive: true });
        for (const [name, accent, en, sub, pt, desc] of pages) {
          const weekly = name.endsWith("weekly");
          if (weekly && device === "android") continue;
          const portuguese = lang === "pt-BR";
          const title = portuguese ? pt : en;
          const subtitle = portuguese ? desc : sub;
          const badge = weekly
            ? portuguese
              ? "Haze Family  ·  Assinatura"
              : "Haze Family  ·  Subscription"
            : "Haze";
          const heading = Math.min(
            118 * scale,
            width / (title.length * 0.49 + 1.5),
          );
          const body = Math.min(
            52 * scale,
            width / (subtitle.length * 0.49 + 3.5),
          );
          const html = `<!doctype html><html lang="${lang}"><meta charset="utf-8"><style>
          @font-face{font-family:Inter;src:url('${file(fonts, "Inter-Regular.ttf")}')}
          @font-face{font-family:Display;src:url('${file(fonts, "InterDisplay-Bold.ttf")}')}
          *{box-sizing:border-box}
          body{margin:0;font-family:Inter;color:#171f35;text-align:center;background:linear-gradient(155deg,#fffdf7 5%,${accent} 98%);height:100vh;overflow:hidden}
          .brand{display:flex;gap:.36em;align-items:center;justify-content:center;padding-top:3.3vh;font: ${54 * scale}px Display;letter-spacing:-.025em}
          svg{width:1.7em;height:1.52em}
          h1{margin:1.25vh 0 .65vh;font:${heading}px/1.06 Display;letter-spacing:-.042em}
          p{margin:0;font:${body}px/1.3 Inter;letter-spacing:-.028em}
          img{display:block;height:76vh;position:absolute;bottom:3vh;left:50%;transform:translateX(-50%);border:.5vh solid #192236;border-radius:3.8vh;box-shadow:0 1.3vh 2.3vh -1vh #17223559;background:#0c1017}
          </style><body><div class="brand"><svg viewBox="0 0 100 90"><rect x="2" y="5" width="96" height="80" rx="32" fill="#171f35"/><g fill="#79eee6"><ellipse cx="30" cy="39" rx="8" ry="11"/><ellipse cx="70" cy="39" rx="8" ry="11"/></g><path d="M39 58Q50 72 61 58" fill="none" stroke="#ffa7c7" stroke-width="6" stroke-linecap="round"/></svg>${badge}</div><h1>${title}</h1><p>${subtitle}</p><img src="${file("raw", device, lang, name + ".png")}" alt=""></body></html>`;
          await page.setContent(html);
          await page.evaluate(async () => {
            await document.fonts.ready;
            await document.images[0].decode();
          });
          const valid = await page.evaluate(() => {
            const [img, head, p] = ["img", "h1", "p"].map((x) =>
              document.querySelector(x).getBoundingClientRect(),
            );
            return (
              img.width > 200 &&
              img.left > 0 &&
              img.top > p.bottom &&
              head.bottom < p.top &&
              document.body.scrollWidth === innerWidth
            );
          });
          if (!valid)
            throw new Error(`Layout overflow in ${device} ${lang} ${name}`);
          const shot = path.join(output, name + ".png");
          await page.screenshot({ path: shot });
          captures.push(pathToFileURL(shot).href);
        }
        await page.setViewport({
          width:
            Math.round((captures.length * 320 * width) / height) +
            10 * captures.length +
            10,
          height: 340,
        });
        await page.setContent(
          '<body style="display:flex;margin:10px;gap:10px;background:#eee">' +
            captures
              .map((src) => '<img height="320" src="' + src + '">')
              .join(""),
        );
        await page.screenshot({
          path: path.join(__dirname, `preview-${device}-${lang}.jpg`),
          quality: 90,
        });
        console.log(device, lang, captures.length);
        await page.setViewport({ width, height });
      }
    }
  } finally {
    await browser.close();
  }
}
run().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
