const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  await page.waitForTimeout(2000);
  // Enable accessibility/semantics - Flutter web often needs a click to enable
  await page.keyboard.press('Tab');
  await page.waitForTimeout(500);
  await page.screenshot({ path: 'review/final_audit/bug_probe_01_home.png' });
  console.log('home');
  // Try clicking Individual area
  await page.mouse.click(195, 475);
  await page.waitForTimeout(1500);
  await page.screenshot({ path: 'review/final_audit/bug_probe_02.png' });
  // Get page content/semantics
  const text = await page.evaluate(() => document.body.innerText.substring(0, 500));
  console.log(text);
  await browser.close();
})();
