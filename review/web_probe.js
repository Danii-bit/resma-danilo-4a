// Review-only probe for the Q-Tales web build.
// Not part of the app. Uses the locally installed Google Chrome, no extra
// browser download and no changes to the Flutter project.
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
  page.on('console', (m) => messages.push(`[console.${m.type()}] ${m.text()}`));
  page.on('pageerror', (e) => messages.push(`[pageerror] ${e.message}`));
  page.on('requestfailed', (r) =>
    messages.push(`[requestfailed] ${r.url()} ${r.failure()?.errorText}`),
  );

  await page.goto(URL, { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(9000);

  // Flutter web exposes a placeholder that, once activated, publishes the
  // semantics tree as DOM nodes. That makes labels readable and taps reliable.
  const placeholder = page.locator('flt-semantics-placeholder');
  let semantics = false;
  if (await placeholder.count()) {
    try {
      await placeholder.click({ force: true, timeout: 5000 });
      semantics = true;
      await page.waitForTimeout(1500);
    } catch (e) {
      messages.push(`[probe] semantics click failed: ${e.message}`);
    }
  }

  await page.screenshot({ path: path.join(OUT, '00_home_390.png') });

  const labels = await page.evaluate(() => {
    const nodes = Array.from(
      document.querySelectorAll('flt-semantics, [aria-label], [role]'),
    );
    return nodes
      .map((n) => ({
        tag: n.tagName.toLowerCase(),
        role: n.getAttribute('role'),
        label: n.getAttribute('aria-label'),
        text: (n.textContent || '').trim().slice(0, 80),
        rect: (() => {
          const r = n.getBoundingClientRect();
          return {
            x: Math.round(r.x),
            y: Math.round(r.y),
            w: Math.round(r.width),
            h: Math.round(r.height),
          };
        })(),
      }))
      .filter((n) => n.label || (n.role && n.role !== 'presentation'));
  });

  console.log('TITLE:', await page.title());
  console.log('SEMANTICS_ENABLED:', semantics);
  console.log('SEMANTIC_NODES:', JSON.stringify(labels, null, 2));
  console.log('MESSAGES:\n' + (messages.join('\n') || '(none)'));
  await browser.close();
})().catch((e) => {
  console.error('PROBE FAILED:', e);
  process.exit(1);
});
