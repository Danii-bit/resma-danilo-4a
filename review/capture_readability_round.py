"""Evidence capture for the readability / data / audio round.

Walks the app and photographs the screens that were reported as problematic:
learner registration with names typed, Story Matches with cards face up, the
vocabulary panel, the progress dashboard for two learners, and a mini-game.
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
URL = 'http://127.0.0.1:8080/'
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

    async def click_xy(self, x, y, hold=0.5):
        await self.cmd('Input.dispatchMouseEvent', {'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.08)
        for t in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': t, 'x': x, 'y': y, 'button': 'left', 'clickCount': 1})
        await asyncio.sleep(hold)

    async def type_text(self, text):
        for ch in text:
            await self.cmd('Input.dispatchKeyEvent', {
                'type': 'keyDown', 'text': ch, 'unmodifiedText': ch, 'key': ch})
            await self.cmd('Input.dispatchKeyEvent', {'type': 'keyUp', 'text': ch})
            await asyncio.sleep(0.05)

    async def enable_semantics(self):
        await self.js(JS_ENABLE_SEMANTICS)
        await asyncio.sleep(1.0)

    async def nodes(self, want=''):
        raw = await self.js(JS_QUERY % json.dumps(want))
        try:
            return json.loads(raw or '[]')
        except Exception:
            return []

    async def click_label(self, want, fb=None, label='', max_y=600, scrolls=0):
        for attempt in range(scrolls + 1):
            found = await self.nodes(want)
            vis = [n for n in found if 40 <= n['y'] <= max_y and n['x'] >= 0]
            if vis:
                n = vis[0]
                print(f"  [tap] '{label or want}' @({n['x']:.0f},{n['y']:.0f})", flush=True)
                await self.click_xy(n['x'], n['y'])
                return True
            if attempt < scrolls:
                await self.wheel(240)
        if fb is not None:
            print(f"  [tap] '{label or want}' FALLBACK {fb}", flush=True)
            await self.click_xy(fb[0], fb[1])
            return False
        print(f"  [tap] '{label or want}' NOT FOUND", flush=True)
        return False

    async def wheel(self, dy, x=180, y=320):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseWheel', 'x': x, 'y': y, 'deltaX': 0, 'deltaY': dy})
        await asyncio.sleep(0.7)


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
  if (p) p.click();
  return 'ok';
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

        print('== boot ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(9.0)
        await c.js('localStorage.clear()')
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(9.0)
        await c.enable_semantics()

        print('== pair setup with names typed ==', flush=True)
        await c.click_label('Start Pair Setup', fb=(180, 351), label='start pair')
        await asyncio.sleep(1.6)
        await c.click_xy(232, 210)          # reader 1 name field
        await c.type_text('Maya')
        await asyncio.sleep(0.4)
        await c.click_xy(232, 382)          # reader 2 name field
        await c.type_text('Leo')
        await asyncio.sleep(0.6)
        await c.shot('f01_pair_setup_named')

        print('== finish setup ==', flush=True)
        await c.click_label('Customize Avatars', fb=(180, 517), label='customize')
        await asyncio.sleep(1.8)
        await c.click_label('Next Reader', fb=(180, 593), label='next reader', max_y=640)
        await asyncio.sleep(1.8)
        await c.click_label('Finish Setup', fb=(180, 593), label='finish setup', max_y=640)
        await asyncio.sleep(2.4)

        print('== profile with both learners ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/profile'})
        await asyncio.sleep(2.4)
        await c.shot('f02_profile_two_learners')

        print('== story match ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/games'})
        await asyncio.sleep(2.4)
        await c.shot('f03_games_hub')
        await c.click_label('Story Match', fb=(180, 250), label='story match')
        await asyncio.sleep(2.6)
        await c.shot('f04_story_match_face_down')
        # Flip two cards so the face-up text is visible.
        await c.click_xy(110, 300)
        await asyncio.sleep(0.8)
        await c.click_xy(250, 300)
        await asyncio.sleep(1.0)
        await c.shot('f05_story_match_face_up')

        print('== vocabulary panel ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/stories'})
        await asyncio.sleep(2.0)
        await c.click_label('The Whispering River', fb=(115, 100), label='story 1')
        await asyncio.sleep(1.8)
        await c.click_label('Start Reading', fb=(180, 600), label='start reading', max_y=640)
        await asyncio.sleep(2.2)
        await c.click_label('whispering', fb=(63, 541), label='a word', max_y=560)
        await asyncio.sleep(1.4)
        await c.shot('f06_word_help')

        print('== progress for learner 1 ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/progress'})
        await asyncio.sleep(2.4)
        await c.shot('f07_progress_learner1')

        print('== done ==', flush=True)


if __name__ == '__main__':
    asyncio.run(main())
