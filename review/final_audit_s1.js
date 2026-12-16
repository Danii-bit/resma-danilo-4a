const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  
  // Login/Mode setup
  await page.mouse.click(195, 475); // Individual
  await page.waitForTimeout(900);
  await page.mouse.click(99, 196); // Avatar
  await page.mouse.click(240, 357); await page.keyboard.type('FinalAuditor');
  await page.mouse.click(195, 510); // Start
  await page.waitForTimeout(1600);
  
  // Map -> Session 1
  await page.mouse.click(195, 795); // Map
  await page.waitForTimeout(2000);
  await page.screenshot({ path: 'review/final_audit/s1_map.png' });
  
  // Session 1 journey
  await page.mouse.click(230, 240); // Session 1 destination
  await page.waitForTimeout(2000);
  await page.screenshot({ path: 'review/final_audit/s1_learn.png' });
  
  // ... (Continue journey for Session 1) ...
  
  await browser.close();
})();
