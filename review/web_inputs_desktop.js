const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  await page.goto('http://localhost:5180', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 });
  await page.mouse.click(683, 443);
  await page.waitForTimeout(1500);
  const info = await page.evaluate(() => ({
    inputs: Array.from(document.querySelectorAll('input,textarea,[contenteditable]')).map((n) => ({ tag: n.tagName, type: n.getAttribute('type'), label: n.getAttribute('aria-label'), placeholder: n.getAttribute('placeholder'), value: n.value, rect: JSON.parse(JSON.stringify(n.getBoundingClientRect())) })),
    active: document.activeElement ? { tag: document.activeElement.tagName, label: document.activeElement.getAttribute('aria-label'), value: document.activeElement.value } : null,
    bodyTextSample: document.body.innerText.slice(0, 200),
  }));
  console.log(JSON.stringify(info, null, 2));
  await browser.close();
})();
