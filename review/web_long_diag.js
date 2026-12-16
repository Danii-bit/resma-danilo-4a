const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  const p = await b.newPage();
  p.on('console', m => console.log(`[${m.type()}] ${m.text().slice(0, 500)}`));
  p.on('pageerror', e => console.log('[pageerror]', e.stack || e.message));
  const t0 = Date.now();
  await p.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  console.log('LOADED in', Date.now() - t0, 'ms');
  let boot = true;
  for (let i = 0; i < 36 && boot; i++) {
    await p.waitForTimeout(5000);
    boot = await p.evaluate(() => !!document.getElementById('boot'));
    console.log('t=', Math.round((Date.now() - t0) / 1000), 's BOOT=', boot);
  }
  await p.screenshot({ path: 'review/web_shots/63_long_diagnostic.png' });
  await b.close();
})();
