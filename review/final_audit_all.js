const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  
  // Login
  await page.mouse.click(195, 475); // Individual
  await page.waitForTimeout(900);
  await page.mouse.click(99, 196); 
  await page.mouse.click(240, 357); await page.keyboard.type('FinalAuditor');
  await page.mouse.click(195, 510); 
  await page.waitForTimeout(1600);
  
  // Journey through sessions 1-8
  const mapPoints = [
    {x: 230, y: 240}, // S1
    {x: 550, y: 260}, // S2
    {x: 270, y: 380}, // S3
    {x: 560, y: 410}, // S4
    {x: 200, y: 550}, // S5
    {x: 480, y: 570}, // S6
    {x: 220, y: 720}, // S7
    {x: 530, y: 730}  // S8
  ];

  for(let i=0; i<8; i++) {
    await page.mouse.click(195, 795); // Map
    await page.waitForTimeout(1000);
    await page.mouse.click(mapPoints[i].x, mapPoints[i].y);
    await page.waitForTimeout(2000);
    await page.screenshot({ path: `review/final_audit/s${i+1}_learn.png` });
  }
  
  await browser.close();
})();
