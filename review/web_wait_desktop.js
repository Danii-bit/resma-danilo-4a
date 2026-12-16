const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  const t0 = Date.now();
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  console.log('READY in', Date.now() - t0, 'ms');
  await page.screenshot({ path: 'review/web_shots/83_desktop_ready.png' });
  await page.mouse.click(683, 443);
  await page.waitForTimeout(2500);
  await page.screenshot({ path: 'review/web_shots/84_desktop_setup.png' });
  await browser.close();
})();
