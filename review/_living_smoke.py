"""Quick smoke capture for the living Adventure Map evidence pass."""
import asyncio
import base64
import copy
import json
import sys
import urllib.request

import websockets

DEBUG = 'http://127.0.0.1:9334'
URL = 'http://127.0.0.1:8765/'
TMP = r'C:\Users\Teacher\AppData\Local\Temp\opencode'

SEED = {
    'version': 3,
    'content_version': 2,
    'player_1': {
        'index': 1, 'name': 'Maria', 'gender': 'girl',
        'avatar': {'gender': 'girl', 'skin': 's3', 'hair_style': 'short',
                   'hair_color': 'h2', 'outfit': 'c1', 'accessory': 'none'},
        'customised': True,
    },
    'player_2': {
        'index': 2, 'name': 'Jose', 'gender': 'boy',
        'avatar': {'gender': 'boy', 'skin': 's3', 'hair_style': 'short',
                   'hair_color': 'h2', 'outfit': 'c2', 'accessory': 'none'},
        'customised': True,
    },
    'pair_ready': True,
    'play_mode': 'partner',
    'team': {
        'unlocked_story': 2,
        'best_scores': {'1': 1.0},
        'activity_results': {},
        'completed_stories': ['1'],
        'attempts': {},
        'seen_map_travels': ['1->2'],
    },
    'rewards': {'stars': 12, 'coins': 40, 'badges': []},
    'settings': {'music': False, 'sfx': False, 'text_scale': 1.0},
    'students': {
        'active_id': 's1', 'next': 3, 'slots': {'1': 's1', '2': 's2'},
        'list': [
            {'id': 's1', 'name': 'Maria', 'grade': 'Grade 4', 'gender': 'girl',
             'avatar': {'gender': 'girl', 'skin': 's3', 'hair_style': 'short',
                        'hair_color': 'h2', 'outfit': 'c1', 'accessory': 'none'},
             'customised': True, 'created_at': 1794653199},
            {'id': 's2', 'name': 'Jose', 'grade': 'Grade 4', 'gender': 'boy',
             'avatar': {'gender': 'boy', 'skin': 's3', 'hair_style': 'short',
                        'hair_color': 'h2', 'outfit': 'c2', 'accessory': 'none'},
             'customised': True, 'created_at': 1794653199},
        ],
        'progress': {
            's1': {'stories': {}, 'skills': {}, 'vocab': {}, 'history': [],
                   'games': {}, 'games_by_story': {}, 'items': {}, 'log': []},
            's2': {'stories': {}, 'skills': {}, 'vocab': {}, 'history': [],
                   'games': {}, 'games_by_story': {}, 'items': {}, 'log': []},
        },
    },
}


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
        path = TMP + '\\' + name + '.png'
        with open(path, 'wb') as f:
            f.write(data)
        print('shot', path, len(data))
        return path


SEED_JSON = json.dumps(copy.deepcopy(SEED), separators=(',', ':'))
SEED_JS = (
    "localStorage.clear();"
    "localStorage.setItem('flutter.qtales_save.raw', JSON.stringify(%s));"
    "localStorage.setItem('flutter.qtales_save_backup.raw', JSON.stringify(%s));"
) % (json.dumps(SEED_JSON), json.dumps(SEED_JSON))

ENABLE_SEMANTICS = r"""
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

SCAN = r"""
(function(){
  const nodes = [];
  function scan(root){
    for (const el of root.querySelectorAll('flt-semantics, [role]')){
      const r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) continue;
      nodes.push({aria: el.getAttribute('aria-label') || '', role: el.getAttribute('role') || '',
                  x: r.x + r.width/2, y: r.y + r.height/2, w: r.width, h: r.height});
    }
    for (const el of root.querySelectorAll('*')){ if (el.shadowRoot) scan(el.shadowRoot); }
  }
  scan(document);
  return JSON.stringify(nodes);
})()
"""


async def main():
    targets = json.loads(urllib.request.urlopen(DEBUG + '/json').read())
    pages = [t for t in targets if t.get('type') == 'page']
    async with websockets.connect(pages[0]['webSocketDebuggerUrl'], max_size=64 * 1024 * 1024) as ws:
        c = Ctl(ws)
        await c.cmd('Page.enable')
        await c.cmd('Runtime.enable')
        await c.cmd('Emulation.setDeviceMetricsOverride', {
            'width': 390, 'height': 844, 'deviceScaleFactor': 2, 'mobile': False})
        await c.cmd('Emulation.setEmulatedMedia', {
            'features': [{'name': 'prefers-reduced-motion', 'value': 'no-preference'}]})
        print('media before', await c.js(
            "JSON.stringify({reduce: matchMedia('(prefers-reduced-motion: reduce)').matches,"
            " dpr: devicePixelRatio, w: innerWidth, h: innerHeight})"))
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(7.0)
        print('seed', await c.js(SEED_JS))
        await c.cmd('Page.reload')
        await asyncio.sleep(9.0)
        print('glass', await c.js("!!document.querySelector('flt-glass-pane')"))
        print('media after', await c.js(
            "JSON.stringify({reduce: matchMedia('(prefers-reduced-motion: reduce)').matches})"))
        await c.shot('smoke_welcome')
        print('sem', await c.js(ENABLE_SEMANTICS))
        await asyncio.sleep(1.5)
        raw = await c.js(SCAN)
        nodes = json.loads(raw or '[]')
        buttons = [n for n in nodes if n['role'] == 'button']
        for n in buttons:
            print('BUTTON', round(n['x'], 1), round(n['y'], 1), round(n['w'], 1),
                  round(n['h'], 1), '|', n['aria'][:90])
        if buttons:
            start = min(buttons, key=lambda n: abs(n['y'] - 667))
            print('clicking start at', start['x'], start['y'])
            await c.cmd('Input.dispatchMouseEvent', {
                'type': 'mouseMoved', 'x': start['x'], 'y': start['y']})
            await asyncio.sleep(0.08)
            for t in ('mousePressed', 'mouseReleased'):
                await c.cmd('Input.dispatchMouseEvent', {
                    'type': t, 'x': start['x'], 'y': start['y'],
                    'button': 'left', 'clickCount': 1})
            await asyncio.sleep(3.0)
        await c.shot('smoke_map_a')
        await asyncio.sleep(3.2)
        await c.shot('smoke_map_b')
        await asyncio.sleep(1.0)
        raw = await c.js(SCAN)
        nodes = json.loads(raw or '[]')
        for n in nodes:
            if 'Story' in n['aria'] or n['role'] == 'button':
                print('NODE', round(n['x'], 1), round(n['y'], 1), round(n['w'], 1),
                      round(n['h'], 1), n['role'], '|', n['aria'][:90])


if __name__ == '__main__':
    asyncio.run(main())
