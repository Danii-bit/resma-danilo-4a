const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  await page.mouse.click(195, 475);
  await page.waitForTimeout(1000);
  await page.mouse.click(99, 196);
  await page.mouse.click(240, 357); await page.keyboard.type('Ana');
  await page.mouse.click(195, 510);
  await page.waitForTimeout(1800);
  await page.mouse.click(195, 795);
  await page.waitForTimeout(2500);
  await page.mouse.click(195, 730);
  await page.waitForTimeout(1800);
  await page.mouse.click(195, 805);
  await page.waitForTimeout(2000);
  for (let i=0;i<4;i++) { await page.mouse.click(264, 796); await page.waitForTimeout(900); }
  await page.mouse.click(195, 430);
  await page.waitForTimeout(1400);
  await page.screenshot({path:'review/web_shots/103_after_q1_tap.png'});
  await browser.close();
})();
