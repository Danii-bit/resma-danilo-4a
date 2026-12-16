// Review-only browser helper for the FINAL_QTALES_QA_AUDIT pass.
//
//   node tool/qa_browser.mjs dump             -> semantics labels + rects
//   node tool/qa_browser.mjs shot <name>      -> saves a PNG into the audit folder
//   node tool/qa_browser.mjs tap <label>      -> taps the smallest node matching
//   node tool/qa_browser.mjs tapxy "x,y"      -> taps a CSS pixel
//   node tool/qa_browser.mjs text <value>     -> types into the focused field
//   node tool/qa_browser.mjs go <hash>        -> navigates to APP + hash
//   node tool/qa_browser.mjs reload           -> reloads, keeping browser storage
//   node tool/qa_browser.mjs clear            -> clears storage, then reloads
//   node tool/qa_browser.mjs size <w,h>       -> resizes the emulated viewport
//   node tool/qa_browser.mjs scroll <dy>      -> wheel scroll
//   node tool/qa_browser.mjs eval <js>        -> evaluates JS in the page
//
// It talks to a headless Chrome started with --remote-debugging-port=9333 and
// keeps the page open between runs, so a journey can be driven step by step.
import fs from 'node:fs';
import path from 'node:path';

const OUT =
  process.env.QA_OUT || 'review/FINAL_QTALES_QA_AUDIT/screenshots';
const APP = 'http://127.0.0.1:8123/';
fs.mkdirSync(OUT, { recursive: true });

const [cmd, arg] = process.argv.slice(2);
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

async function ready() {
  for (let i = 0; i < 60; i++) {
    await wait(500);
    if (await evaluate(`!!document.querySelector('flutter-view, flt-glass-pane')`))
      return;
  }
  throw new Error('flutter view never appeared');
}

async function semantics() {
  await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
  await wait(600);
}

async function shot(name) {
  await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: 3, y: 700 });
  await wait(450);
  const { data } = await send('Page.captureScreenshot', { format: 'png' });
  fs.writeFileSync(path.join(OUT, `${name}.png`), Buffer.from(data, 'base64'));
  console.log('captured', path.join(OUT, `${name}.png`));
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

function labelPoint(label) {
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
    return { x: b.x + b.width / 2, y: b.y + b.height / 2, r: b };
  })()`);
}

await send('Page.enable');
await send('Runtime.enable');
await send('Network.enable');
await send('Network.setCacheDisabled', { cacheDisabled: true });
const VIEW = (process.env.QTALES_SIZE || '390x844').split('x').map(Number);
const VIEW_DSF = Number(process.env.QTALES_DSF || 2);
await send('Emulation.setDeviceMetricsOverride', {
  width: VIEW[0],
  height: VIEW[1],
  deviceScaleFactor: VIEW_DSF,
  mobile: VIEW[0] < 900,
});

if (cmd === 'go') {
  await send('Page.navigate', { url: `${APP}#${arg}` });
  await ready();
  await semantics();
  await wait(2000);
  console.log('opened', arg);
} else if (cmd === 'cacheclear') {
  await send('Network.clearBrowserCache');
  await send('Page.reload', { ignoreCache: true });
  await ready();
  await semantics();
  await wait(3000);
  console.log('browser cache cleared and reloaded');
} else if (cmd === 'reload') {
  await send('Page.reload');
  await ready();
  await semantics();
  await wait(2500);
  console.log('reloaded');
} else if (cmd === 'clear') {
  await evaluate(`(() => {
    localStorage.clear();
    sessionStorage.clear();
    return Object.keys(localStorage).length;
  })()`);
  await send('Page.reload');
  await ready();
  await semantics();
  await wait(2500);
  console.log('storage cleared and reloaded');
} else if (cmd === 'shot') {
  await shot(arg);
} else if (cmd === 'tap') {
  const p = await labelPoint(arg);
  if (!p) throw new Error(`no node for ${arg}`);
  await tap(p.x, p.y);
  console.log('tapped', arg, Math.round(p.x), Math.round(p.y));
} else if (cmd === 'tapxy') {
  const [x, y] = arg.split(',').map(Number);
  await tap(x, y);
  console.log('tapped at', x, y);
} else if (cmd === 'size') {
  const [width, height] = arg.split(',').map(Number);
  await send('Emulation.setDeviceMetricsOverride', {
    width,
    height,
    deviceScaleFactor: VIEW_DSF,
    mobile: width < 900,
  });
  await evaluate(`window.dispatchEvent(new Event('resize'))`);
  await wait(1200);
  console.log('viewport', await evaluate('innerWidth + "x" + innerHeight'));
} else if (cmd === 'eval') {
  console.log(JSON.stringify(await evaluate(arg)));
} else if (cmd === 'text') {
  await send('Input.insertText', { text: arg });
  await wait(700);
  console.log('typed', arg);
} else if (cmd === 'scroll') {
  await send('Input.dispatchMouseEvent', {
    type: 'mouseWheel',
    x: 195,
    y: 500,
    deltaX: 0,
    deltaY: Number(arg),
  });
  await wait(800);
} else if (cmd === 'dump') {
  const nodes = await evaluate(`(() => {
    return [...document.querySelectorAll('flt-semantics, [aria-label]')]
      .map((n) => {
        const b = n.getBoundingClientRect();
        return {
          label: (n.getAttribute('aria-label') || n.textContent || '')
            .replace(/\\s+/g, ' ').trim().slice(0, 90),
          role: n.getAttribute('role') || '',
          x: Math.round(b.x), y: Math.round(b.y),
          w: Math.round(b.width), h: Math.round(b.height),
        };
      })
      .filter((n) => n.label && n.w > 0);
  })()`);
  console.log(JSON.stringify(nodes, null, 1));
} else {
  console.log('unknown command');
}
ws.close();
