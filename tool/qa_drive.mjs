// Review-only scripted driver for the QA walk.
//
//   node tool/qa_drive.mjs <steps.json>
//
// Each step is one of:
//   { "tap": "label" }            tap the smallest semantics node containing label
//   { "tapRe": "^[ABC] " }        tap the smallest node whose label matches the regex
//   { "tapxy": "x,y" }
//   { "shot": "name" }            save a PNG into the audit screenshots folder
//   { "text": "value" }
//   { "scroll": 400 }
//   { "wait": 1200 }
//   { "dump": true }              print the current labels
//   { "eval": "js" }
//
// It talks to the headless Chrome on port 9333 and prints one line per step so
// the transcript can be pasted into the QA report.
import fs from 'node:fs';
import path from 'node:path';

const OUT = process.env.QA_OUT || 'review/FINAL_QTALES_QA_AUDIT/screenshots';
const stepsFile = process.argv[2];
const steps = JSON.parse(fs.readFileSync(stepsFile, 'utf8'));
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
const evaluate = async (expression) =>
  (
    await send('Runtime.evaluate', {
      expression,
      awaitPromise: true,
      returnByValue: true,
    })
  ).result?.value;

async function semantics() {
  await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
  await wait(500);
}

async function find(re, contains, minY = 0) {
  return evaluate(`(() => {
    const nodes = [...document.querySelectorAll('flt-semantics, [aria-label]')];
    const hits = [];
    for (const n of nodes) {
      const raw = (n.getAttribute('aria-label') || n.textContent || '')
        .replace(/\\s+/g, ' ').trim();
      if (!raw) continue;
      const ok = ${contains ? `raw.toLowerCase().includes(${JSON.stringify((contains || '').toLowerCase())})` : `new RegExp(${JSON.stringify(re)}).test(raw)`};
      if (!ok) continue;
      const b = n.getBoundingClientRect();
      if (b.width < 2 || b.height < 2) continue;
      if (b.top < ${minY}) continue;
      hits.push({ label: raw.slice(0, 80), x: b.x + b.width / 2, y: b.y + b.height / 2, a: b.width * b.height });
    }
    hits.sort((a, b) => a.a - b.a);
    return hits;
  })()`);
}

async function tap(x, y, settle = 900) {
  for (const type of ['mousePressed', 'mouseReleased']) {
    await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 });
  }
  await wait(settle);
}

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 390,
  height: 844,
  deviceScaleFactor: 2,
  mobile: true,
});
await semantics();

for (const step of steps) {
  if (step.tap !== undefined) {
    const hit = (await find(null, step.tap, step.below ?? 0))[0];
    if (!hit) {
      console.log(`MISS tap ${step.tap}`);
      continue;
    }
    await tap(hit.x, hit.y, step.settle ?? 900);
    console.log(`tap "${step.tap}" -> ${hit.label}`);
  } else if (step.tapNth !== undefined) {
    const [label, nth] = step.tapNth;
    const hits = await find(null, label, step.below ?? 0);
    const hit = hits[nth ?? 0];
    if (!hit) {
      console.log(`MISS tapNth ${label} #${nth}`);
      continue;
    }
    await tap(hit.x, hit.y, step.settle ?? 900);
    console.log(`tapNth "${label}" #${nth} -> ${hit.label} @${Math.round(hit.y)}`);
  } else if (step.tapRe !== undefined) {
    const hit = (await find(step.tapRe, null, step.below ?? 0))[0];
    if (!hit) {
      console.log(`MISS tapRe ${step.tapRe}`);
      continue;
    }
    await tap(hit.x, hit.y, step.settle ?? 900);
    console.log(`tapRe /${step.tapRe}/ -> ${hit.label}`);
  } else if (step.tapxy !== undefined) {
    const [x, y] = step.tapxy.split(',').map(Number);
    await tap(x, y, step.settle ?? 900);
    console.log(`tapxy ${x},${y}`);
  } else if (step.shot !== undefined) {
    await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: 3, y: 700 });
    await wait(400);
    const { data } = await send('Page.captureScreenshot', { format: 'png' });
    fs.writeFileSync(path.join(OUT, `${step.shot}.png`), Buffer.from(data, 'base64'));
    console.log(`shot ${step.shot}`);
  } else if (step.text !== undefined) {
    await send('Input.insertText', { text: step.text });
    await wait(600);
    console.log(`text ${step.text}`);
  } else if (step.scroll !== undefined) {
    await send('Input.dispatchMouseEvent', {
      type: 'mouseWheel',
      x: 195,
      y: 500,
      deltaX: 0,
      deltaY: step.scroll,
    });
    await wait(700);
    console.log(`scroll ${step.scroll}`);
  } else if (step.wait !== undefined) {
    await wait(step.wait);
    console.log(`wait ${step.wait}`);
  } else if (step.dump) {
    const labels = await evaluate(`[...document.querySelectorAll('flt-semantics, [aria-label]')]
      .map((n) => (n.getAttribute('aria-label') || n.textContent || '').replace(/\\s+/g, ' ').trim())
      .filter((l) => l && l.length < 160)`);
    console.log('DUMP ' + JSON.stringify([...new Set(labels)], null, 1));
  } else if (step.eval !== undefined) {
    console.log('EVAL ' + JSON.stringify(await evaluate(step.eval)));
  }
}
ws.close();
