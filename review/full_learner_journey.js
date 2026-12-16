const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  
  // Helper to wait and click
  const click = async (x, y, timeout = 2000) => {
    await page.mouse.click(x, y);
    await page.waitForTimeout(timeout);
  };

  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  
  // 1. Initial Launch & Onboarding (Individual)
  await click(195, 475); // Individual Mode
  await click(99, 196); // Avatar
  await click(240, 357); await page.keyboard.type('JourneyLearner');
  await click(195, 510); // Start
  
  // 2. Journey Sessions 1-8
  const mapPoints = [
    {x: 230, y: 240}, {x: 550, y: 260}, {x: 270, y: 380}, {x: 560, y: 410},
    {x: 200, y: 550}, {x: 480, y: 570}, {x: 220, y: 720}, {x: 530, y: 730}
  ];

  for(let i=0; i<8; i++) {
    await click(195, 795); // Map tab
    await click(mapPoints[i].x, mapPoints[i].y); // Session destination
    
    // LEARN
    await click(195, 700); // Begin Learning
    await click(350, 400); // Read story (scroll)
    await click(350, 750); // Continue
    
    // EXPLORE
    await click(350, 750); // Next
    
    // SIMULATE
    await click(200, 400); // Answer
    await click(350, 750); // Next
    
    // PLAY
    await click(147, 800); // Games tab
    await click(150, 480); // Open game
    await page.waitForTimeout(5000); // Simulate gameplay
    await click(350, 750); // Result
    
    // PROGRESS/MAP
    await page.waitForTimeout(2000);
    await page.screenshot({ path: `review/final_audit/journey_s${i+1}_complete.png` });
  }
  
  // 3. Partner Mode Setup
  await page.mouse.click(350, 95); // Profile/Menu
  // ... (Further Partner Mode testing)
  
  await browser.close();
})();
