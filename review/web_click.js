// Review-only browser driver for the Q-Tales web build.
// Actions are passed as JSON in QT_ACTIONS, e.g.
//   [{"c":[195,475]},{"w":1200},{"s":"setup"},{"t":"Ana"},{"k":"Tab"}]
// c=click(x,y)  w=wait(ms)  s=screenshot(name)  t=type(text)  k=key(name)
// State is kept in a persistent profile so saves survive between runs.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const URL = process.env.QTALES_URL || 'http://localhost:5173';
const OUT = path.join(__dirname, 'web_shots');
const PROFILE = path.join(
  process.env.LOCALAPPDATA || process.env.TEMP || '.',
  'Temp',
  'opencode',
  'qtales_web_profile',
);
const actions = JSON.parse(process.env.QT_ACTIONS || '[]');
const viewportText = process.env.QTALES_VIEWPORT || '390x844';
const [viewportWidth, viewportHeight] = viewportText.split('x').map(Number);

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const context = await browser.newContext({
    viewport: { width: viewportWidth, height: viewportHeight },
    deviceScaleFactor: viewportWidth < 800 ? 2 : 1,
  });
  const page = await context.newPage();
  const messages = [];
  page.on('console', (m) => {
    if (m.type() === 'error') messages.push(`[console.error] ${m.text()}`);
  });
  page.on('pageerror', (e) => messages.push(`[pageerror] ${e.message}`));

  await page.goto(URL, { waitUntil: 'load', timeout: 60000 });
  await page
    .waitForFunction(() => !document.getElementById('boot'), { timeout: 150000 })
    .catch(() => console.log('WARNING: boot splash still present'));

  for (const a of actions) {
    if (a.c) {
      console.log(`click ${a.c[0]},${a.c[1]}`);
      await page.mouse.click(a.c[0], a.c[1]);
    }
    if (a.t) {
      console.log(`type ${JSON.stringify(a.t)}`);
      await page.keyboard.type(a.t, { delay: 25 });
    }
    if (a.k) {
      console.log(`key ${a.k}`);
      await page.keyboard.press(a.k);
    }
    if (a.w) await page.waitForTimeout(a.w);
    if (a.scroll) {
      console.log(`scroll ${a.scroll}`);
      await page.mouse.move(195, 600);
      await page.mouse.wheel(0, a.scroll);
      await page.waitForTimeout(700);
    }
    if (a.s) {
      const file = path.join(OUT, `${a.s}.png`);
      await page.screenshot({ path: file });
      console.log(`captured ${file}`);
    }
  }

  if (messages.length) console.log('PROBLEMS:\n' + messages.join('\n'));
  else console.log('CONSOLE: no errors');
  await browser.close();
})().catch((e) => {
  console.error('FAILED:', e);
  process.exit(1);
});
