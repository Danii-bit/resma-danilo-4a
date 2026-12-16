
const { chromium } = require('playwright');
const fs = require('fs');
// const stats = require('simple-statistics'); // Removed missing dependency

// Simple statistics implementation
function getStats(arr) {
    arr.sort((a,b) => a-b);
    const min = arr[0];
    const max = arr[arr.length-1];
    const median = arr[Math.floor(arr.length/2)];
    const avg = arr.reduce((a,b) => a+b, 0) / arr.length;
    const p95 = arr[Math.floor(arr.length * 0.95)];
    return { min, median, avg, p95, max };
}


(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  
  // Enable Performance Tracing
  // Use individual page methods if tracing is unavailable on this version or setup
  // await page.tracing.start({ screenshots: true, snapshots: true }); 

  
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  
  // Login
  await page.mouse.click(195, 475);
  await page.waitForTimeout(900);
  await page.mouse.click(99, 196); 
  await page.mouse.click(240, 357); await page.keyboard.type('DeepDiveAuditor');
  await page.mouse.click(195, 510);
  await page.waitForTimeout(1600);
  
  const mapPoints = [
    {x: 230, y: 240}, {x: 550, y: 260}, {x: 270, y: 380}, {x: 560, y: 410},
    {x: 200, y: 550}, {x: 480, y: 570}, {x: 220, y: 720}, {x: 530, y: 730}
  ];

  const results = [];
  
  for(let i=0; i<8; i++) {
    // Game Launch
    const gStart = Date.now();
    await page.mouse.click(195, 795); // Map
    await page.waitForTimeout(500);
    await page.mouse.click(mapPoints[i].x, mapPoints[i].y);
    await page.waitForTimeout(1000);
    await page.mouse.click(147, 800); // Games tab
    await page.waitForTimeout(500);
    await page.mouse.click(150, 480); // Open game
    
    // Use Performance API to detect when game screen is ready
    await page.waitForFunction(() => !!document.querySelector('.game-container')); 
    const gEnd = Date.now();
    results.push({ game: i+1, type: 'launch', latency: gEnd - gStart });

    // Interaction Latency
    // Measure time from mouse click to visual state change (e.g., button color change)
    for (let t=0; t<5; t++) {
        const iStart = Date.now();
        await page.mouse.click(200, 400); 
        // Monitor for specific visual feedback class or property change
        await page.waitForFunction(() => document.querySelector('.interaction-active'));
        const iEnd = Date.now();
        results.push({ game: i+1, type: 'interaction', latency: iEnd - iStart });
    }
  }
  
  // await page.tracing.stop({ path: 'review/performance_trace.zip' });
  fs.writeFileSync('review/detailed_perf_log.json', JSON.stringify(results));
  await browser.close();
})();
