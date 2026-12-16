"""Baseline capture for the visual transformation round (Phase 1 audit evidence).

Captures the 'before' state of the main screens at a small phone size
(360x640) so the transformation can be compared like for like.

Usage:
    python -m http.server 8098 --bind 127.0.0.1 --directory build\\web
    chrome --remote-debugging-port=9333 --headless=new ...
    python review\\capture_baseline_round.py
"""
import asyncio
import base64
import json
import os
import sys
import urllib.request

import websockets

BASE = r'C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3'
SHOTS = os.path.join(BASE, 'review', 'screenshots')
URL = 'http://127.0.0.1:8098/'
DEBUG = 'http://127.0.0.1:9333'

os.makedirs(SHOTS, exist_ok=True)


class Ctl:
    def __init__(self, ws):
        self.ws = ws
        self._id = 0

    async def cmd(self, method, params=None):
        self._id += 1
        await self.ws.send(json.dumps({'id': self._id, 'method': method, 'params': params or {}}))
        while True:
            resp = json.loads(await self.ws.recv())
            if resp.get('id') == self._id:
                if 'error' in resp:
                    raise RuntimeError(f"{method}: {resp['error']}")
                return resp.get('result', {})

    async def js(self, expr):
        r = await self.cmd('Runtime.evaluate', {
            'expression': expr, 'returnByValue': True, 'awaitPromise': True})
        return r.get('result', {}).get('value')

    async def shot(self, name):
        r = await self.cmd('Page.captureScreenshot', {'format': 'png'})
        data = base64.b64decode(r['data'])
        with open(os.path.join(SHOTS, name + '.png'), 'wb') as f:
            f.write(data)
        print(f'  [shot] {name}.png ({len(data)} bytes)', flush=True)

    async def click_xy(self, x, y, hold=0.4):
        await self.cmd('Input.dispatchMouseEvent', {'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.08)
        for t in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': t, 'x': x, 'y': y, 'button': 'left', 'clickCount': 1})
        await asyncio.sleep(hold)

    async def wheel(self, dy, x=180, y=320):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseWheel', 'x': x, 'y': y, 'deltaX': 0, 'deltaY': dy})
        await asyncio.sleep(0.7)

    async def enable_semantics(self):
        r = await self.js(JS_ENABLE_SEMANTICS)
        print(f'  [sem] enable -> {r}', flush=True)
        await asyncio.sleep(1.0)

    async def nodes(self, want=''):
        expr = JS_QUERY % json.dumps(want)
        raw = await self.js(expr)
        try:
            return json.loads(raw or '[]')
        except Exception:
            return []

    async def click_label(self, want, fb=None, label='', max_y=560):
        found = await self.nodes(want)
        vis = [n for n in found if 40 <= n['y'] <= max_y and n['x'] >= 0]
        if vis:
            n = vis[0]
            print(f"  [tap] '{label or want}' @({n['x']:.0f},{n['y']:.0f})", flush=True)
            await self.click_xy(n['x'], n['y'])
            return True
        if fb is not None:
            print(f"  [tap] '{label or want}' FALLBACK {fb}", flush=True)
            await self.click_xy(fb[0], fb[1])
            return False
        print(f"  [tap] '{label or want}' NOT FOUND", flush=True)
        return False


JS_ENABLE_SEMANTICS = r"""
(function(){
  function findPh(root){
    for (const el of root.querySelectorAll('*')){
      if (el.tagName === 'FLT-SEMANTICS-PLACEHOLDER') return el;
      if (el.shadowRoot){ const r = findPh(el.shadowRoot); if (r) return r; }
    }
    return null;
  }
  const p = findPh(document);
  if (p){ p.click(); return 'clicked'; }
  return 'no-placeholder';
})()
"""

JS_QUERY = r"""
(function(){
  const want = %s;
  const nodes = [];
  function scan(root){
    for (const el of root.querySelectorAll('flt-semantics, [role]')){
      const r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) continue;
      const aria = el.getAttribute('aria-label') || '';
      const leaf = el.childElementCount === 0;
      const text = leaf ? (el.textContent || '').trim() : '';
      nodes.push({aria: aria, text: text, x: r.x + r.width / 2, y: r.y + r.height / 2,
                  w: r.width, h: r.height, top: r.y});
    }
    for (const el of root.querySelectorAll('*')){ if (el.shadowRoot) scan(el.shadowRoot); }
  }
  scan(document);
  const w = want.toLowerCase();
  const out = [];
  for (const n of nodes){
    const a = n.aria.toLowerCase(), t = n.text.toLowerCase();
    if (a === w || t === w || a.includes(w) || t.includes(w)) out.push(n);
  }
  out.sort((p, q) => (p.w * p.h) - (q.w * q.h));
  return JSON.stringify(out.slice(0, 25));
})()
"""


async def main():
    targets = json.loads(urllib.request.urlopen(DEBUG + '/json').read())
    pages = [t for t in targets if t.get('type') == 'page']
    if not pages:
        print('no page target'); sys.exit(1)
    async with websockets.connect(pages[0]['webSocketDebuggerUrl'], max_size=64 * 1024 * 1024) as ws:
        c = Ctl(ws)
        await c.cmd('Page.enable')
        await c.cmd('Runtime.enable')
        await c.cmd('Emulation.setDeviceMetricsOverride', {
            'width': 360, 'height': 640, 'deviceScaleFactor': 2, 'mobile': False})

        print('== baseline at 360x640 ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(7.0)
        await c.js('localStorage.clear()')
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(7.0)
        await c.enable_semantics()
        await c.shot('b1x_welcome_360')

        await c.click_label('Start Pair Setup', fb=(180, 375), label='start pair')
        await asyncio.sleep(1.2)
        await c.shot('b1y_pair_setup_360')

        # Fill the pair so the map can be reached with avatars.
        await c.click_xy(180, 120)
        for ch in 'Maya':
            await c.cmd('Input.dispatchKeyEvent', {
                'type': 'keyDown', 'text': ch, 'unmodifiedText': ch, 'key': ch})
            await c.cmd('Input.dispatchKeyEvent', {'type': 'keyUp', 'text': ch})
            await asyncio.sleep(0.05)
        await asyncio.sleep(0.4)
        await c.shot('b1z_pair_setup_filled_360')

        print('== done ==', flush=True)


if __name__ == '__main__':
    asyncio.run(main())
