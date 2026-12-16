const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const OUT = 'review/answer_audit_20261108';
fs.mkdirSync(OUT, { recursive: true });
const URL = 'http://localhost:5180';
const W = async (ms) => new Promise(r => setTimeout(r, ms));

async function enableSemantics(page) {
  return page.evaluate(() => {
    const glass = document.querySelector('flt-glass-pane');
    const root = glass && glass.shadowRoot;
    if (!root) return 'no-shadow-root';
    const ph = root.querySelector('flt-semantics-placeholder');
    if (!ph) return 'no-placeholder';
    ph.click();
    return 'clicked';
  });
}
async function dumpSem(page, name) {
  const nodes = await page.evaluate(() => {
    const glass = document.querySelector('flt-glass-pane');
    const root = glass && glass.shadowRoot;
    if (!root) return { err: 'no-shadow-root', nodes: [] };
    const nodes = Array.from(root.querySelectorAll('flt-semantics')).map((n) => {
      const r = n.getBoundingClientRect();
      return { label: n.getAttribute('aria-label')||'', role: n.getAttribute('role')||'', text: (n.textContent||'').trim().slice(0,150), x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) };
    }).filter(n => (n.label||n.text) && n.w>0 && n.h>0);
    return { err: null, nodes };
  });
  fs.writeFileSync(path.join(OUT, name+'.json'), JSON.stringify(nodes, null, 2));
  console.log(`DUMP ${name}: ${nodes.nodes?.length||0} nodes, err=${nodes.err}`);
  return nodes.nodes || [];
}
async function clickByText(page, pattern, name) {
  const nodes = await dumpSem(page, name||'_click_'+pattern.slice(0,20));
  const re = new RegExp(pattern, 'i');
  // prefer button-like or smaller/more specific
  const matches = nodes.filter(n => re.test(n.label) || re.test(n.text));
  const n = matches.sort((a,b)=> (a.w*a.h)-(b.w*b.h))[0];
  if (!n) { console.log('MISS:', pattern, 'in', nodes.length, 'nodes'); return null; }
  await page.mouse.click(n.x + Math.min(n.w/2, n.w-2), n.y + Math.min(n.h/2, n.h-2));
  console.log('HIT:', pattern, '=>', (n.label||n.text).slice(0,70), `@${n.x},${n.y}`);
  return n;
}

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  await page.goto(URL, { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => !document.getElementById('boot'), null, { timeout: 240000 }).catch(()=>console.log('boot timeout'));
  await W(2500);
  console.log('sem:', await enableSemantics(page));
  await W(1500);
  await page.screenshot({ path: path.join(OUT, '01_home.png') });
  await dumpSem(page, '01_home');
  await browser.close();
})();
