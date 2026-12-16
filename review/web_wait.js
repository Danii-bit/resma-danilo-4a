const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  const p = await b.newPage({ viewport: { width: 390, height: 844 } });
  const msgs = [];
  p.on('console', m => msgs.push(`[${m.type()}] ${m.text()}`));
  p.on('pageerror', e => msgs.push(`[pageerror] ${e.message}\n${e.stack}`));
  await p.goto('http://localhost:5173', { waitUntil: 'load' });
  for (let i = 0; i < 6; i++) {
    await p.waitForTimeout(5000);
    const state = await p.evaluate(() => ({
      boot: !!document.getElementById('boot'),
      glass: !!document.querySelector('flt-glass-pane'),
      scene: !!document.querySelector('flt-scene-host'),
      canvases: document.querySelectorAll('canvas').length,
    }));
    console.log(`t+${(i+1)*5}s`, JSON.stringify(state));
  }
  await p.screenshot({ path: 'review/web_shots/01_home_wait30.png' });
  console.log(msgs.join('\n'));
  await b.close();
})();
