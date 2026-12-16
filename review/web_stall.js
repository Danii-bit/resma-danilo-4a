const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  const p = await b.newPage();
  p.on('console', m => console.log(`[${m.type()}] ${m.text().slice(0, 300)}`));
  p.on('pageerror', e => console.log('[pageerror]', e.message));
  await p.goto(process.env.QTALES_URL || 'http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await p.waitForTimeout(45000);
  console.log('BOOT:', await p.evaluate(() => !!document.getElementById('boot')));
  await p.screenshot({ path: 'review/web_shots/22_stall.png' });
  await b.close();
})();
