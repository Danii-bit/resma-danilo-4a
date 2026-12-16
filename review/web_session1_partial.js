const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  const t0 = Date.now();
  console.log('READY', Date.now());
  await page.mouse.click(195, 475); // Set Up Readers
  await page.waitForTimeout(1200);
  await page.mouse.click(99, 196); // Individual
  await page.mouse.click(240, 357); await page.keyboard.type('Ana');
  await page.mouse.click(195, 510);
  await page.waitForTimeout(2000);
  await page.mouse.click(195, 795); // Finish Setup
  await page.waitForTimeout(3000);
  await page.mouse.click(195, 730); // Continue Learning
  await page.waitForTimeout(2200);
  await page.screenshot({ path: 'review/web_shots/100_session1_intro.png' });
  await page.mouse.click(195, 805); // Start Reading
  await page.waitForTimeout(2500);
  await page.screenshot({ path: 'review/web_shots/101_session1_reader.png' });
  await browser.close();
})();
