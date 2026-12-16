// Review-only: wait for the real Flutter frame, enable the semantics tree and
// dump every labelled node with its on-screen rectangle.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const URL = process.env.QTALES_URL || 'http://localhost:5173';
const OUT = path.join(__dirname, 'web_shots');
fs.mkdirSync(OUT, { recursive: true });

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const context = await browser.newContext({
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: 2,
  });
  const page = await context.newPage();
  const messages = [];
  page.on('console', (m) => {
    if (m.type() === 'error' || m.type() === 'warning') {
      messages.push(`[${m.type()}] ${m.text()}`);
    }
  });
  page.on('pageerror', (e) => messages.push(`[pageerror] ${e.message}`));

  await page.goto(URL, { waitUntil: 'load', timeout: 60000 });
  await page
    .waitForFunction(() => !document.getElementById('boot'), { timeout: 90000 })
    .catch(() => console.log('WARNING: boot splash still present after 90s'));

  // The accessibility placeholder lives inside the glass pane's shadow root.
  const enabled = await page.evaluate(() => {
    const glass = document.querySelector('flt-glass-pane');
    const root = glass && glass.shadowRoot;
    if (!root) return 'no-shadow-root';
    const ph = root.querySelector('flt-semantics-placeholder');
    if (!ph) return 'no-placeholder';
    ph.click();
    return 'clicked';
  });
  await page.waitForTimeout(2000);

  await page.screenshot({ path: path.join(OUT, '00_home_390.png') });

  const nodes = await page.evaluate(() => {
    const glass = document.querySelector('flt-glass-pane');
    const root = glass && glass.shadowRoot;
    if (!root) return [];
    return Array.from(root.querySelectorAll('flt-semantics'))
      .map((n) => {
        const r = n.getBoundingClientRect();
        return {
          label: n.getAttribute('aria-label'),
          role: n.getAttribute('role'),
          tag: n.tagName.toLowerCase(),
          text: (n.textContent || '').trim().slice(0, 100),
          x: Math.round(r.x),
          y: Math.round(r.y),
          w: Math.round(r.width),
          h: Math.round(r.height),
          children: n.children.length,
        };
      })
      .filter((n) => (n.label || n.text) && n.w > 0 && n.h > 0);
  });

  console.log('SEMANTICS:', enabled);
  console.log(JSON.stringify(nodes, null, 1));
  console.log('MESSAGES:\n' + (messages.join('\n') || '(none)'));
  await browser.close();
})().catch((e) => {
  console.error('FAILED:', e);
  process.exit(1);
});
