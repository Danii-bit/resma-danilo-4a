const { chromium } = require('playwright');
(async () => {
  console.log('launching');
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  console.log('launched');
  const p = await b.newPage();
  await p.goto('http://localhost:5173', { waitUntil: 'load', timeout: 30000 });
  console.log('loaded', await p.title());
  await p.waitForTimeout(20000);
  const boot = await p.evaluate(() => !!document.getElementById('boot'));
  console.log('boot present', boot);
  await p.screenshot({ path: 'review/web_shots/13_min.png' });
  await b.close();
  console.log('closed');
})();
