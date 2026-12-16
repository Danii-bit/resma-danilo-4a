const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(150000);
  const data = await page.evaluate(() => {
    const nodes = Array.from(document.querySelectorAll('*'));
    return {
      title: document.title,
      buttons: nodes.filter(n => n.getAttribute('role') === 'button').map(n => ({text: n.textContent?.trim(), label: n.getAttribute('aria-label'), rect: JSON.stringify(n.getBoundingClientRect())})).slice(0, 30),
      textNodes: nodes.map(n => n.textContent?.trim()).filter(t => t && t.includes('Set Up')).slice(0, 10),
      semanticLabels: nodes.map(n => n.getAttribute('aria-label')).filter(Boolean).slice(0, 30),
      bodyChildren: document.body.children.length,
      boot: !!document.getElementById('boot'),
    };
  });
  console.log(JSON.stringify(data, null, 2));
  await browser.close();
})();
