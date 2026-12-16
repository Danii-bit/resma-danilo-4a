// Review-only CDP driver. Connects to the long-lived headless Chrome started
// for this review, performs actions and leaves the browser (and its save data)
// alive for the next step.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const OUT = path.join(__dirname, 'web_shots');
const actions = JSON.parse(process.env.QT_ACTIONS || '[]');

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.connectOverCDP('http://localhost:9444');
  const context = browser.contexts()[0];
  const page = context.pages().find((p) => p.url().includes('localhost:5173')) ||
    context.pages()[0];
  await page.setViewportSize({ width: 390, height: 844 });

  // Wait for the Flutter first frame only if the splash is still up.
  const boot = await page.evaluate(() => !!document.getElementById('boot'));
  if (boot) {
    console.log('waiting for first frame...');
    await page
      .waitForFunction(() => !document.getElementById('boot'), { timeout: 120000 })
      .catch(() => console.log('WARNING: boot splash still present'));
  }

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
    if (a.s) {
      const file = path.join(OUT, `${a.s}.png`);
      await page.screenshot({ path: file });
      console.log(`captured ${file}`);
    }
  }

  console.log('PAGE:', page.url(), 'BOOT:', await page.evaluate(() => !!document.getElementById('boot')));
  // Deliberately no browser.close(): this is a long-lived review browser.
})().catch((e) => {
  console.error('FAILED:', e);
  process.exit(1);
});
