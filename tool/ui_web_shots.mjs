// Review-only browser walker. Talks to a headless Chrome started with
// --remote-debugging-port=9333, uses the pair already set up in that profile,
// taps the real UI and saves PNGs at a 390x844 phone viewport.
//
//   node tool/ui_web_shots.mjs <outDir>
//
// No npm dependencies: Node 22+ ships a native WebSocket.
import fs from 'node:fs';
import path from 'node:path';

const OUT = process.argv[2] || 'review/QTALES_UNIFIED_UI_DESIGN/browser';
const APP = 'http://127.0.0.1:8123/';
fs.mkdirSync(OUT, { recursive: true });

const targets = await (await fetch('http://127.0.0.1:9333/json/list')).json();
const page = targets.find((t) => t.type === 'page');
if (!page) throw new Error('no page target');

const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((resolve, reject) => {
  ws.onopen = resolve;
  ws.onerror = reject;
});

let nextId = 1;
const pending = new Map();
ws.onmessage = (event) => {
  const msg = JSON.parse(event.data);
  if (msg.id && pending.has(msg.id)) {
    const { resolve, reject } = pending.get(msg.id);
    pending.delete(msg.id);
    if (msg.error) reject(new Error(JSON.stringify(msg.error)));
    else resolve(msg.result);
  }
};
function send(method, params = {}) {
  const id = nextId++;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
}

const wait = (ms) => new Promise((r) => setTimeout(r, ms));

async function evaluate(expression) {
  const r = await send('Runtime.evaluate', {
    expression,
    awaitPromise: true,
    returnByValue: true,
  });
  return r.result?.value;
}

async function shot(name) {
  // Park the pointer on empty canvas so a hover tooltip never ends up in a
  // review screenshot.
  await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: 3, y: 700 });
  await wait(500);
  const { data } = await send('Page.captureScreenshot', { format: 'png' });
  fs.writeFileSync(path.join(OUT, `${name}.png`), Buffer.from(data, 'base64'));
  console.log('captured', name);
}

async function tap(x, y, settle = 900) {
  for (const type of ['mousePressed', 'mouseReleased']) {
    await send('Input.dispatchMouseEvent', {
      type,
      x,
      y,
      button: 'left',
      clickCount: 1,
    });
  }
  await wait(settle);
}

/** Centre of the smallest semantics node whose label contains [label]. */
async function labelPoint(label) {
  return evaluate(`(() => {
    const wanted = ${JSON.stringify(label)}.toLowerCase();
    const nodes = [...document.querySelectorAll('flt-semantics, [aria-label]')];
    const hits = nodes.filter((n) => {
      const l = (n.getAttribute('aria-label') || n.textContent || '')
        .replace(/\\s+/g, ' ').trim().toLowerCase();
      return l.includes(wanted);
    });
    if (!hits.length) return null;
    hits.sort((a, b) => {
      const ra = a.getBoundingClientRect();
      const rb = b.getBoundingClientRect();
      return ra.width * ra.height - rb.width * rb.height;
    });
    const b = hits[0].getBoundingClientRect();
    return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
  })()`);
}

async function tapLabel(label) {
  const p = await labelPoint(label);
  if (!p) {
    console.log(`no semantics node for ${label}`);
    return false;
  }
  await tap(p.x, p.y);
  return true;
}

async function wheel(dy) {
  await send('Input.dispatchMouseEvent', {
    type: 'mouseWheel',
    x: 195,
    y: 500,
    deltaX: 0,
    deltaY: dy,
  });
  await wait(700);
}

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 390,
  height: 844,
  deviceScaleFactor: 2,
  mobile: true,
});
await send('Page.navigate', { url: APP });

for (let i = 0; i < 40; i++) {
  await wait(500);
  if (await evaluate(`!!document.querySelector('flutter-view, flt-glass-pane')`))
    break;
}
await wait(3000);
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await wait(1200);

await shot('00_welcome');

// Welcome -> map (the pair from setup is already saved).
await tap(195, 675, 1400);
await shot('01_home_map');

// Bottom navigation: Map 49, Games 146, Progress 243, Profile 341 (y 815).
await tap(146, 815, 1500);
await shot('02_games');
await tap(243, 815, 1500);
await shot('03_progress');
await tap(341, 815, 1500);
await shot('04_profile');

// Settings lives below the fold on the profile screen.
await wheel(900);
if (!(await tapLabel('Settings'))) {
  await tap(195, 700, 1500);
}
await wait(900);
await shot('05_settings');

// Back to the profile, then the map, then the library from its header.
await tap(377, 815, 1500); // bottom nav stays visible on Settings? no: use back
await tap(24, 30, 1200);
await tap(49, 815, 1500);
await tap(309, 30, 1500);
await shot('06_library');

console.log('done');
ws.close();
