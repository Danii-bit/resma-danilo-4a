const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  await page.mouse.click(195, 475);
  await page.waitForTimeout(1200);
  await page.mouse.click(240, 357); await page.keyboard.type('Ana');
  await page.mouse.click(240, 535); await page.keyboard.type('Ben');
  await page.mouse.click(195, 700);
  await page.waitForTimeout(1800);
  await page.mouse.click(195, 795);
  await page.waitForTimeout(1800);
  await page.mouse.click(195, 795);
  await page.waitForTimeout(3500);
  await page.screenshot({ path: 'review/web_shots/121_partner_avatars.png' });
  await browser.close();
})();
