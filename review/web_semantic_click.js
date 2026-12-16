const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(150000);
  await page.locator('button[aria-label="Enable accessibility"]').dispatchEvent('click');
  await page.waitForTimeout(1500);
  const before = await page.evaluate(() => Array.from(document.querySelectorAll('[role="button"]')).map(n => ({ text: n.textContent?.trim(), label: n.getAttribute('aria-label') })).slice(0, 50));
  console.log('BUTTONS', JSON.stringify(before, null, 2));
  const setup = page.getByRole('button', { name: /Set Up Readers/i });
  console.log('SETUP COUNT', await setup.count());
  if (await setup.count()) await setup.click();
  await page.waitForTimeout(2500);
  await page.screenshot({ path: 'review/web_shots/82_desktop_semantic_setup.png' });
  await browser.close();
})();
