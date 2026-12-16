"""Measure the running web build while the story page animates.

The story page now has a drifting sky and a swaying foreground, so this
measures the reader rather than the map: the counters are reset, the reader
is opened and left alone for twelve seconds, and the numbers the app itself
reports are read back.

These are WEB numbers from whatever machine is running the capture. They are
not device numbers.

Usage:
    python -m http.server 8080 --bind 127.0.0.1 --directory build\\web
    chrome --remote-debugging-port=9333 --headless=new ...
    python review\\measure_reader_frames.py
"""
import asyncio
import json
import os
import sys
import urllib.request

import websockets

BASE = r'C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3'
SHOTS = os.path.join(BASE, 'review', 'screenshots')
URL = 'http://127.0.0.1:8080/'
DEBUG = 'http://127.0.0.1:9333'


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

    async def click_xy(self, x, y, hold=0.45):
        await self.cmd('Input.dispatchMouseEvent', {'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.08)
        for t in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': t, 'x': x, 'y': y, 'button': 'left', 'clickCount': 1})
        await asyncio.sleep(hold)

    async def semantics_text(self):
        expr = """
        (function(){
          const out = [];
          function scan(root){
            for (const el of root.querySelectorAll('flt-semantics')){
              const t = (el.textContent || '').trim();
              if (t) out.push(t);
            }
            for (const el of root.querySelectorAll('*')){
              if (el.shadowRoot) scan(el.shadowRoot);
            }
          }
          scan(document);
          return JSON.stringify(out);
        })()
        """
        raw = await self.js(expr)
        try:
            return json.loads(raw or '[]')
        except Exception:
            return []


async def main():
    targets = json.loads(urllib.request.urlopen(DEBUG + '/json').read())
    pages = [t for t in targets if t.get('type') == 'page']
    if not pages:
        print('no page target')
        sys.exit(1)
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

        print('== set the pair up ==', flush=True)
        await c.click_xy(180, 351)
        await asyncio.sleep(1.4)
        await c.click_xy(180, 517)
        await asyncio.sleep(1.6)
        await c.click_xy(180, 593)
        await asyncio.sleep(1.6)
        await c.click_xy(180, 593)
        await asyncio.sleep(2.5)

        print('== reset the counters ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/diagnostics'})
        await asyncio.sleep(2.5)
        texts = await c.semantics_text()
        for t in texts:
            if 'reset' in t.lower():
                print('   found:', t.replace('\n', ' | '))
                break
        # The button sits under the measurements card.
        await c.click_xy(180, 555)
        await asyncio.sleep(1.5)

        print('== open the story page and leave it alone ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/stories'})
        await asyncio.sleep(2.4)
        await c.click_xy(115, 100)
        await asyncio.sleep(2.0)
        await c.click_xy(180, 600)
        await asyncio.sleep(2.5)
        await asyncio.sleep(12.0)

        print('== read the numbers ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/diagnostics'})
        await asyncio.sleep(2.5)
        texts = await c.semantics_text()
        print('\n  the app reports (web, this machine):')
        for t in texts:
            if 'ms' in t or 'frame' in t.lower() or 'startup' in t.lower():
                print('   ', t.replace('\n', ' | '))

        import base64
        r = await c.cmd('Page.captureScreenshot', {'format': 'png'})
        with open(os.path.join(SHOTS, 'perf_diagnostics_reader_web.png'), 'wb') as f:
            f.write(base64.b64decode(r['data']))
        print('\n  wrote review/screenshots/perf_diagnostics_reader_web.png')


if __name__ == '__main__':
    asyncio.run(main())
