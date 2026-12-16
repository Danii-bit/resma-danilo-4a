const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  
  const results = [];
  const log = (name, start, end) => {
    results.push({ name, latency: end - start });
  };

  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  
  // Login
  await page.mouse.click(195, 475); // Individual
  await page.waitForTimeout(900);
  await page.mouse.click(99, 196); 
  await page.mouse.click(240, 357); await page.keyboard.type('PerfAuditor');
  await page.mouse.click(195, 510); 
  await page.waitForTimeout(1600);
  
  const mapPoints = [
    {x: 230, y: 240}, {x: 550, y: 260}, {x: 270, y: 380}, {x: 560, y: 410},
    {x: 200, y: 550}, {x: 480, y: 570}, {x: 220, y: 720}, {x: 530, y: 730}
  ];

  for(let i=0; i<8; i++) {
    const sStart = Date.now();
    await page.mouse.click(195, 795); // Map
    await page.waitForTimeout(1000);
    await page.mouse.click(mapPoints[i].x, mapPoints[i].y);
    await page.waitForTimeout(2000);
    
    // Time Game Launch
    const gStart = Date.now();
    await page.mouse.click(147, 800); // Games tab
    await page.waitForTimeout(1000);
    await page.mouse.click(150, 480); // Open game
    await page.waitForTimeout(2000);
    log(`Game ${i+1} Launch`, gStart, Date.now());

    // Time Interaction
    const iStart = Date.now();
    await page.mouse.click(200, 400); // Simulate gameplay interaction
    await page.waitForTimeout(500);
    log(`Game ${i+1} Interaction`, iStart, Date.now());
    
    await page.mouse.click(350, 750); // Finish/Result
    await page.waitForTimeout(2000);
    log(`Session ${i+1} Total`, sStart, Date.now());
  }
  
  fs.writeFileSync('review/performance_log.json', JSON.stringify(results));
  await browser.close();
})();
