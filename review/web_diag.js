const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  const p = await b.newPage();
  p.on('console', m => console.log(`[${m.type()}] ${m.text().slice(0, 500)}`));
  p.on('pageerror', e => console.log('[pageerror]', e.stack || e.message));
  p.on('requestfailed', r => console.log('[requestfailed]', r.url(), r.failure()?.errorText));
  p.on('response', r => { if (r.status() >= 400) console.log('[http', r.status() + ']', r.url()); });
  const t0 = Date.now();
  await p.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  console.log('LOADED in', Date.now() - t0, 'ms');
  for (let i = 0; i < 12; i++) {
    await p.waitForTimeout(5000);
    const boot = await p.evaluate(() => !!document.getElementById('boot'));
    console.log('t=', Math.round((Date.now() - t0) / 1000), 's BOOT=', boot);
    if (!boot) break;
  }
  await p.screenshot({ path: 'review/web_shots/62_diagnostic.png' });
  await b.close();
})();
