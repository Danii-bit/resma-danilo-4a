"""Phase 3 avatar POC capture driver (Q-Tales AppDev_v3).

Walks the real app in Chrome and photographs the new avatar renderer where it
actually appears: the welcome screen, the avatar editor (default look, a styled
look and the option tiles), the second reader, the adventure map and the
profile list.

Review tooling only: it never touches lib/, assets/ or the app itself.

Run:
    python -m http.server 8098 --bind 127.0.0.1 --directory build\\web
    chrome --remote-debugging-port=9333 --headless=new ...
    python review\\capture_avatar_run.py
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
        msg = {'id': self._id, 'method': method, 'params': params or {}}
        await self.ws.send(json.dumps(msg))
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

    async def wheel(self, dy, x=195, y=430):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseWheel', 'x': x, 'y': y, 'deltaX': 0, 'deltaY': dy})
        await asyncio.sleep(0.7)

    async def type_text(self, text):
        for ch in text:
            await self.cmd('Input.dispatchKeyEvent', {
                'type': 'keyDown', 'text': ch, 'unmodifiedText': ch, 'key': ch})
            await self.cmd('Input.dispatchKeyEvent', {'type': 'keyUp', 'text': ch})
            await asyncio.sleep(0.06)

    async def enable_semantics(self):
        r = await self.js(JS_ENABLE_SEMANTICS)
        print(f'  [sem] enable -> {r}', flush=True)
        await asyncio.sleep(1.0)

    async def nodes(self, want='', exact=False):
        expr = JS_QUERY % (json.dumps(want), 'true' if exact else 'false')
        raw = await self.js(expr)
        if not raw:
            return []
        try:
            return json.loads(raw)
        except Exception:
            return []

    async def click_label(self, want, fb=None, exact=False, hold=0.5, scrolls=0,
                          label='', max_y=750):
        """Clicks a semantics node.

        Nodes hidden behind the sticky bottom bar (y > max_y) are ignored and
        the page is scrolled instead, so a tap never lands on the wrong widget.
        """
        for attempt in range(scrolls + 1):
            found = await self.nodes(want, exact=exact)
            vis = [n for n in found if 60 <= n['y'] <= max_y and n['x'] >= 0]
            if vis:
                n = vis[0]
                print(f"  [tap] '{label or want}' @({n['x']:.0f},{n['y']:.0f}) "
                      f"aria='{n['aria'][:56]}'", flush=True)
                await self.click_xy(n['x'], n['y'], hold)
                return True
            if attempt < scrolls:
                await self.wheel(240)
        if fb is not None:
            print(f"  [tap] '{label or want}' FALLBACK {fb}", flush=True)
            await self.click_xy(fb[0], fb[1], hold)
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
  const exact = %s;
  const nodes = [];
  function scan(root){
    for (const el of root.querySelectorAll('flt-semantics, [role]')){
      const r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) continue;
      const aria = el.getAttribute('aria-label') || '';
      const leaf = el.childElementCount === 0;
      const text = leaf ? (el.textContent || '').trim() : '';
      nodes.push({aria: aria, text: text, role: el.getAttribute('role') || '',
                  x: r.x + r.width / 2, y: r.y + r.height / 2,
                  w: r.width, h: r.height, left: r.x, top: r.y});
    }
    for (const el of root.querySelectorAll('*')){
      if (el.shadowRoot) scan(el.shadowRoot);
    }
  }
  scan(document);
  if (!want) return JSON.stringify(nodes.slice(0, 250));
  const w = want.toLowerCase();
  const out = [];
  for (const n of nodes){
    const a = n.aria.toLowerCase();
    const t = n.text.toLowerCase();
    let score = -1;
    if (exact){
      if (a === w || t === w) score = 3;
    } else {
      if (a === w || t === w) score = 3;
      else if (a.includes(w)) score = 2;
      else if (t.includes(w)) score = 1;
    }
    if (score > 0){ n.score = score; out.push(n); }
  }
  out.sort((p, q) => (q.score - p.score) || ((p.w * p.h) - (q.w * q.h)) || (p.top - q.top));
  return JSON.stringify(out.slice(0, 30));
})()
"""


async def main():
    targets = json.loads(urllib.request.urlopen(DEBUG + '/json').read())
    pages = [t for t in targets if t.get('type') == 'page']
    if not pages:
        print('no page target'); sys.exit(1)
    ws_url = pages[0]['webSocketDebuggerUrl']
    print('target:', pages[0].get('url'), flush=True)

    async with websockets.connect(ws_url, max_size=64 * 1024 * 1024) as ws:
        c = Ctl(ws)
        await c.cmd('Page.enable')
        await c.cmd('Runtime.enable')
        await c.cmd('Emulation.setDeviceMetricsOverride', {
            'width': 390, 'height': 844, 'deviceScaleFactor': 2, 'mobile': False})

        print('== boot app (fresh) ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(7.0)
        await c.js('localStorage.clear()')
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(7.0)
        await c.enable_semantics()
        await c.shot('a01_welcome')

        print('== pair setup ==', flush=True)
        await c.click_label('Start Pair Setup', fb=(195, 487), label='start pair')
        await asyncio.sleep(1.2)
        await c.shot('a02_pair_setup')
        await c.click_xy(195, 156)
        await c.type_text('Maya')
        await asyncio.sleep(0.4)
        await c.click_xy(195, 364)
        await c.type_text('Leo')
        await asyncio.sleep(0.4)
        await c.click_label('Customize Avatars', fb=(195, 516), label='customize avatars')

        print('== avatar editor: reader 1 ==', flush=True)
        await asyncio.sleep(1.4)
        await c.shot('a03_avatar_editor_default')

        print('== pick a look (reader 1) ==', flush=True)
        await c.click_label('Rich Cocoa', label='skin Rich Cocoa', scrolls=2)
        await c.click_label('Braids', label='hair Braids', scrolls=2)
        await c.click_label('Chestnut', label='hair Chestnut', scrolls=6)
        await c.click_label('Trail Jacket', label='outfit Trail Jacket', scrolls=6)
        await c.click_label('Star Pin', label='accessory Star Pin', scrolls=6)
        await asyncio.sleep(0.6)
        for _ in range(5):
            await c.wheel(-700)
        await asyncio.sleep(0.9)
        await c.shot('a04_avatar_editor_styled')

        print('== option tiles ==', flush=True)
        await c.wheel(420)
        await asyncio.sleep(0.7)
        await c.shot('a05_avatar_editor_options')

        await c.click_label('Next Reader', fb=(195, 798), label='next reader', max_y=840)
        await asyncio.sleep(1.6)

        print('== avatar editor: reader 2 ==', flush=True)
        await c.shot('a06_avatar_editor_reader2')
        await c.click_label('Long', label='hair Long', scrolls=2)
        await c.click_label('Auburn', label='hair Auburn', scrolls=6)
        await c.click_label('Plum Pinafore', label='outfit Plum Pinafore', scrolls=6)
        await c.click_label('Coral Bow', label='accessory Coral Bow', scrolls=6)
        await asyncio.sleep(0.6)
        for _ in range(5):
            await c.wheel(-700)
        await asyncio.sleep(0.9)
        await c.shot('a07_avatar_editor_reader2_styled')
        await c.click_label('Finish Setup', fb=(195, 798), label='finish setup', max_y=840)

        print('== map ==', flush=True)
        await asyncio.sleep(2.0)
        await c.shot('a08_map_avatars')

        print('== profile ==', flush=True)
        await c.click_label('Profile', fb=(341, 800), exact=True, label='tab profile')
        await asyncio.sleep(1.8)
        await c.shot('a09_profile_avatars')

        print('== done ==', flush=True)


if __name__ == '__main__':
    asyncio.run(main())
