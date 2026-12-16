"""Visual acceptance review driver for Q-Tales AppDev_v3 (v2 - fixed run).

Fixes vs v1:
  - mouseMoved sent before each click (no hover-first quirks).
  - click_label never scrolls unless asked (v1 wheeled during failed label
    searches, which scrolled the game board and pressed in-game elements).
  - Game exit sequence: play 2 cards -> dismiss feedback -> X -> Leave dialog
    -> finished card -> See My Story Result.
  - Verified coordinates from v1 screenshots for fallbacks (vocab word, etc).

Review tooling only: never touches lib/, assets/ or the app itself.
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

    async def click_xy(self, x, y, hold=0.35):
        await self.cmd('Input.dispatchMouseEvent', {'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.08)
        for t in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': t, 'x': x, 'y': y, 'button': 'left', 'clickCount': 1})
        await asyncio.sleep(hold)

    async def wheel(self, dy, x=195, y=430):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseWheel', 'x': x, 'y': y, 'deltaX': 0, 'deltaY': dy})
        await asyncio.sleep(0.6)

    async def type_text(self, text):
        for ch in text:
            await self.cmd('Input.dispatchKeyEvent', {
                'type': 'keyDown', 'text': ch, 'unmodifiedText': ch, 'key': ch})
            await self.cmd('Input.dispatchKeyEvent', {'type': 'keyUp', 'key': ch})
            await asyncio.sleep(0.06)

    async def enable_semantics(self):
        r = await self.js(JS_ENABLE_SEMANTICS)
        print(f'  [sem] enable -> {r}', flush=True)
        await asyncio.sleep(0.9)

    async def nodes(self, want='', exact=False):
        expr = JS_QUERY % (json.dumps(want), 'true' if exact else 'false')
        raw = await self.js(expr)
        if not raw:
            return []
        try:
            return json.loads(raw)
        except Exception:
            return []

    async def click_label(self, want, fb=None, exact=False, hold=0.5, scrolls=0, label=''):
        for attempt in range(scrolls + 1):
            found = await self.nodes(want, exact=exact)
            vis = [n for n in found if 0 <= n['y'] <= 843 and n['x'] >= 0]
            if vis:
                n = vis[0]
                print(f"  [tap] '{label or want}' via semantics @({n['x']:.0f},{n['y']:.0f}) "
                      f"w={n['w']:.0f} h={n['h']:.0f} aria='{n['aria'][:48]}'", flush=True)
                await self.click_xy(n['x'], n['y'], hold)
                return True
            if attempt < scrolls:
                await self.wheel(260)
        if fb is not None:
            print(f"  [tap] '{label or want}' FALLBACK coords {fb}", flush=True)
            await self.click_xy(fb[0], fb[1], hold)
            return False
        print(f"  [tap] '{label or want}' not found / skipped", flush=True)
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
  if (!want) return JSON.stringify(nodes.slice(0, 200));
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
        await asyncio.sleep(6.0)
        await c.js('localStorage.clear()')
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(6.0)
        await c.enable_semantics()
        await c.shot('01_welcome')

        # ---- pair setup ----
        print('== pair setup ==', flush=True)
        await c.click_label('Start Pair Setup', fb=(195, 487), label='start pair')
        await asyncio.sleep(1.0)
        await c.shot('02_pair_setup')
        await c.click_xy(195, 156)
        await c.type_text('Maya')
        await asyncio.sleep(0.5)
        await c.click_xy(195, 364)
        await c.type_text('Leo')
        await asyncio.sleep(0.5)
        await c.shot('03_pair_filled')
        await c.click_label('Customize Avatars', fb=(195, 516), label='customize')

        # ---- avatar reader 1 ----
        print('== avatar reader 1 ==', flush=True)
        await asyncio.sleep(1.0)
        await c.shot('04a_avatar_reader1_default')
        await c.click_label('s4', fb=(198, 278), exact=True, label='skin s4')
        await c.click_label('braids', fb=(240, 354), exact=True, label='hair braids')
        await c.click_label('h3', fb=(151, 430), exact=True, label='hair color h3')
        await c.click_label('c5', fb=(259, 506), exact=True, label='outfit c5')
        await c.click_label('star_pin', fb=(188, 582), exact=True, label='accessory star_pin')
        await c.shot('04b_avatar_reader1_styled')
        await c.click_label('Next Reader', fb=(195, 646), label='next reader')

        # ---- avatar reader 2 ----
        print('== avatar reader 2 ==', flush=True)
        await asyncio.sleep(1.0)
        await c.click_label('spiky', fb=(112, 354), exact=True, label='hair spiky')
        await c.click_label('c2', fb=(97, 506), exact=True, label='outfit c2')
        await c.click_label('cap', fb=(112, 582), exact=True, label='accessory cap')
        await c.shot('05_avatar_reader2')
        await c.click_label('Finish Setup', fb=(195, 646), label='finish setup')

        # ---- map ----
        print('== adventure map ==', flush=True)
        await asyncio.sleep(1.4)
        await c.shot('06_map')
        await c.click_label('Go', fb=(334, 664), exact=True, label='Go (next story)')

        # ---- story intro ----
        print('== story intro ==', flush=True)
        await asyncio.sleep(1.0)
        await c.shot('07_story_intro')
        await c.click_label('Start Reading', fb=(195, 376), label='start reading')

        # ---- reader ----
        print('== reader ==', flush=True)
        await asyncio.sleep(1.2)
        await c.shot('08_reader_page1')
        await c.click_label('whispering', fb=(153, 448), exact=True, label='vocab word whispering')
        await asyncio.sleep(0.9)
        await c.shot('09_vocab_dialog')
        await c.click_label('Got it', fb=(300, 520), label='got it')
        await asyncio.sleep(0.5)
        await c.click_label('Word list', fb=(362, 28), label='word list icon')
        await asyncio.sleep(0.9)
        await c.shot('10_word_list')
        await c.click_xy(195, 90)
        await asyncio.sleep(0.7)
        for n in range(3):
            await c.click_label('Next', fb=(300, 805), exact=True, label=f'next page {n+2}')
            await asyncio.sleep(0.9)
        await c.shot('11_reader_page4')
        await c.click_label('Take Activities', fb=(300, 805), label='take activities')

        # ---- activities ----
        print('== activities ==', flush=True)
        await asyncio.sleep(1.2)
        await c.shot('12_activity_main_idea')
        await c.click_label('A trip to the river market', fb=(195, 206), label='answer: trip to market')
        await asyncio.sleep(0.9)
        await c.shot('13_activity_correct_dialog')
        await c.click_label('Continue', fb=(315, 470), label='dialog continue 1')

        await asyncio.sleep(1.1)
        await c.shot('14_activity_detail')
        await c.click_label('Vegetables, fruits', fb=(195, 262), label='answer: vegetables')
        await asyncio.sleep(0.9)
        await c.click_label('Continue', fb=(315, 470), label='dialog continue 2')

        await asyncio.sleep(1.1)
        await c.shot('15_activity_order')
        for item in ['Maria and her mother walked down to the river market.',
                     'They filled the basket with food from the vendors.',
                     'Maria thanked the vendors for helping their community.']:
            await c.click_label(item, fb=(195, 360), exact=True, label='order chip')
            await asyncio.sleep(0.5)
        await c.shot('16_activity_order_filled')
        await c.click_label('Check Order', fb=(330, 640), label='check order')
        await asyncio.sleep(0.9)
        await c.click_label('Continue', fb=(315, 470), label='dialog continue 3')

        await asyncio.sleep(1.1)
        await c.shot('17_activity_sentence')
        await c.click_label('Maria appreciated', fb=(195, 376), label='answer: appreciated')
        await asyncio.sleep(0.9)
        await c.click_label('Continue', fb=(315, 470), label='dialog continue 4')

        await asyncio.sleep(1.1)
        await c.shot('18_activity_detective')
        await c.click_label('The village likes to keep old sayings', fb=(195, 262), label='answer: village sayings')
        await asyncio.sleep(0.9)
        await c.click_label('Continue', fb=(315, 470), label='dialog continue 5')

        # ---- game: story match ----
        print('== game: story match ==', flush=True)
        await asyncio.sleep(1.6)
        await c.shot('19_game_story_match')
        await c.click_xy(115, 420)
        await asyncio.sleep(0.8)
        await c.click_xy(275, 420)
        await asyncio.sleep(1.0)
        await c.shot('19b_game_feedback')
        await c.click_label('Continue', label='dismiss game feedback')   # only if dialog open
        await asyncio.sleep(0.6)
        await c.click_xy(26, 28)              # appbar X -> leave dialog
        await asyncio.sleep(1.0)
        await c.shot('20_game_leave_dialog')
        await c.click_label('Leave', exact=True, fb=(330, 495), label='leave game')
        await asyncio.sleep(1.2)
        await c.shot('21_game_finished_card')
        await c.click_label('See My Story Result', fb=(195, 470), label='see result')

        # ---- result ----
        print('== result ==', flush=True)
        await asyncio.sleep(1.5)
        await c.shot('22_result_top')
        await c.wheel(360)
        await c.shot('23_result_stats')
        await c.wheel(520)
        await c.shot('24_result_more')
        await c.click_label('Back to the Map', scrolls=10, fb=(195, 700), label='back to map')

        # ---- map after win ----
        print('== map after completion ==', flush=True)
        await asyncio.sleep(1.5)
        await c.shot('25_map_after_win')
        await c.click_label('Games', fb=(146, 800), exact=True, label='tab games')
        await asyncio.sleep(1.3)
        await c.shot('26_games_hub')
        await c.wheel(430)
        await c.shot('26b_games_hub_challenges')
        await c.wheel(-430)
        await c.click_label('Build The Story', fb=(195, 416), label='build the story')

        # ---- build the story ----
        print('== game: build the story ==', flush=True)
        await asyncio.sleep(1.6)
        await c.shot('27_game_build_story')
        await c.click_xy(195, 430)
        await asyncio.sleep(0.8)
        await c.shot('27b_game_build_story_tapped')
        await c.click_xy(26, 28)
        await asyncio.sleep(1.0)
        await c.click_label('Leave', exact=True, fb=(330, 495), label='leave build story')
        await asyncio.sleep(1.2)
        await c.click_label('Back to Games', fb=(195, 548), label='back to games')

        # ---- progress ----
        print('== progress ==', flush=True)
        await asyncio.sleep(1.2)
        await c.click_label('Progress', fb=(244, 800), exact=True, label='tab progress')
        await asyncio.sleep(1.5)
        await c.shot('28_progress')
        await c.wheel(430)
        await c.shot('28b_progress_scrolled')
        await c.wheel(-430)

        # ---- profile ----
        print('== profile ==', flush=True)
        await c.click_label('Profile', fb=(341, 800), exact=True, label='tab profile')
        await asyncio.sleep(1.5)
        await c.shot('29_profile')
        await c.click_label('Settings', fb=(195, 490), label='settings button')

        # ---- settings ----
        print('== settings ==', flush=True)
        await asyncio.sleep(1.2)
        await c.shot('30_settings')
        await c.click_label('XL', fb=(330, 320), exact=True, label='text size XL')
        await asyncio.sleep(0.8)
        await c.shot('30b_settings_xl')
        await c.click_label('Normal', fb=(195, 320), exact=True, label='text size normal')
        await asyncio.sleep(0.5)
        await c.wheel(430)
        await c.shot('30c_settings_lower')
        await c.click_label('Diagnostics', scrolls=4, fb=(195, 560), label='diagnostics tile')

        # ---- diagnostics ----
        print('== diagnostics ==', flush=True)
        await asyncio.sleep(1.2)
        await c.shot('31_diagnostics')
        await c.click_label('Show frame overlay', fb=(195, 160), label='overlay switch')
        await asyncio.sleep(0.8)
        await c.shot('31b_diagnostics_overlay_on')
        await c.click_label('Back', exact=True, fb=(24, 28), label='back 1')
        await asyncio.sleep(0.9)
        await c.click_label('Back', exact=True, fb=(24, 28), label='back 2')
        await asyncio.sleep(0.9)
        await c.click_label('Map', exact=True, fb=(49, 800), label='tab map')
        await asyncio.sleep(1.5)
        await c.shot('32_map_with_overlay')

        # ---- tablet pass ----
        print('== tablet pass 800x1280 ==', flush=True)
        await c.cmd('Emulation.setDeviceMetricsOverride', {
            'width': 800, 'height': 1280, 'deviceScaleFactor': 1.5, 'mobile': False})
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(6.5)
        await c.enable_semantics()
        await c.shot('33_tablet_welcome')
        await c.click_label('Continue Adventure', fb=(400, 698), label='tablet continue')
        await asyncio.sleep(1.5)
        await c.shot('34_tablet_map')
        await c.click_label('Go', exact=True, scrolls=2, fb=(735, 1149), label='tablet Go')
        await asyncio.sleep(1.4)
        await c.click_label('Start Reading', scrolls=2, fb=(400, 426), label='tablet start reading')
        await asyncio.sleep(1.5)
        await c.shot('35_tablet_reader')

        print('== done ==', flush=True)


if __name__ == '__main__':
    asyncio.run(main())
