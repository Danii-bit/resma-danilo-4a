const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  await page.mouse.click(195, 475);
  await page.waitForTimeout(900);
  await page.mouse.click(99, 196);
  await page.mouse.click(240, 357); await page.keyboard.type('Reviewer');
  await page.mouse.click(195, 510);
  await page.waitForTimeout(1600);
  await page.mouse.click(195, 795);
  await page.waitForTimeout(3000);
  await page.mouse.click(147, 800);
  await page.waitForTimeout(1200);
  await page.mouse.click(350, 95);
  await page.waitForTimeout(700);
  await page.mouse.click(150, 479); // The Whispering River
  await page.waitForTimeout(800);
  await page.screenshot({ path: 'review/web_shots/games_practice_story.png' });
  await browser.close();
})();
