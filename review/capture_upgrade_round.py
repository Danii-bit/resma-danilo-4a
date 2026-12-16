"""Evidence capture for the readability, data, audio and analytics round.

Walks the real app in a browser and photographs the screens the teacher
reported on:

- pair setup with two names typed in
- the story page with its drifting environment
- the word panel with the English meaning, the Cebuano and the example
- a story activity with its shuffled answer options
- the progress dashboard for the first learner
- the same dashboard for the second learner, with different numbers
- the pair view, which is kept apart from the individual records
- Story Match, the mini-game the report mentions

These are WEB captures from the machine that ran them. They are not device
measurements.

Usage:
    python -m http.server 8080 --bind 127.0.0.1 --directory build\\web
    chrome --remote-debugging-port=9333 --headless=new ...
    python review\\capture_upgrade_round.py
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
        await asyncio.sleep(1.2)

    async def nodes(self, want=''):
        raw = await self.js(JS_QUERY % json.dumps(want))
        try:
            return json.loads(raw or '[]')
        except Exception:
            return []

    async def click_label(self, want, fb=None, label='', max_y=620, scrolls=0,
                         exact=False, tries=3):
        for attempt in range(scrolls + 1):
            for _ in range(tries):
                found = await self.nodes(want)
                vis = [n for n in found if 30 <= n['y'] <= max_y and n['x'] >= 0]
                if exact:
                    vis = [n for n in vis
                           if n['text'].strip().lower() == want.lower()]
                if vis:
                    n = vis[0]
                    print(f"  [tap] '{label or want}' @({n['x']:.0f},{n['y']:.0f})",
                          flush=True)
                    await self.click_xy(n['x'], n['y'])
                    return True
                await asyncio.sleep(0.8)
            if attempt < scrolls:
                await self.wheel(240)
        if fb is not None:
            print(f"  [tap] '{label or want}' FALLBACK {fb}", flush=True)
            await self.click_xy(fb[0], fb[1])
            return False
        print(f"  [tap] '{label or want}' NOT FOUND", flush=True)
        return False

    async def has_label(self, want):
        found = await self.nodes(want)
        return any(30 <= n['y'] <= 620 for n in found)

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


# The five activities of story 1, with a short handle on each answer.
# The handles are the first words of the authored choices, so the capture
# picks the real answer instead of guessing at a position.
MAIN_IDEA_RIGHT = 'A trip to the river market'
MAIN_IDEA_WRONG = 'A boat race'
DETAIL_RIGHT = 'Vegetables, fruits'
DETAIL_WRONG = 'Toys and new clothes'
ORDER = ['Maria and her mother walked down', 'They filled the basket',
         'Maria thanked the vendors']
# The same events in the wrong order, so the learner gets that one wrong.
ORDER_WRONG = [ORDER[2], ORDER[0], ORDER[1]]
SENTENCE_RIGHT = 'Maria appreciated'
SENTENCE_WRONG = 'Maria was angry'
DETECTIVE_RIGHT = 'The village likes to keep'
DETECTIVE_WRONG = 'The river only makes noise'


async def answer_activity(c, handle, shots_prefix=None):
    """Taps one answer and closes the feedback."""
    if isinstance(handle, list):
        # The ordering activity: build the order, then check it.
        # The list of events is short and the button row sits over it, so the
        # events are tapped well above the row.
        await c.wheel(-200, 180, 480)
        await asyncio.sleep(0.5)
        for part in handle:
            await c.click_label(part, label='event', max_y=540, scrolls=2)
            await asyncio.sleep(0.8)
            # The order card grows and squeezes the list, so the next event
            # is scrolled into view inside the list itself.
            await c.wheel(150, 180, 480)
            await asyncio.sleep(0.5)
        await c.click_label('Check Order', fb=(240, 600), label='check order', max_y=640)
    else:
        await c.click_label(handle, label='answer', max_y=620, scrolls=1)
    await asyncio.sleep(1.5)
    if shots_prefix:
        await c.shot(shots_prefix)
    await c.click_label('Continue', fb=(263, 440), label='continue', max_y=615)
    await asyncio.sleep(2.0)


async def answer_activities(c, plan, shots_prefix=None):
    """Answers the story activities in order."""
    answered = 0
    for i, handle in enumerate(plan):
        prefix = shots_prefix if (shots_prefix and i == 0) else None
        await answer_activity(c, handle, prefix)
        answered += 1
    return answered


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
        await c.enable_semantics()
        await asyncio.sleep(2.0)

        print('== pair setup with two names ==', flush=True)
        await c.click_label('Start Pair Setup', fb=(180, 396), label='start pair')
        await asyncio.sleep(1.6)
        await c.click_xy(232, 210)
        await c.type_text('Maya')
        await asyncio.sleep(0.4)
        await c.click_xy(232, 382)
        await c.type_text('Leo')
        await asyncio.sleep(0.6)
        await c.shot('g01_pair_setup_names')

        print('== finish setup ==', flush=True)
        await c.click_label('Customize Avatars', fb=(180, 517), label='customize')
        await asyncio.sleep(1.8)
        await c.click_label('Next Reader', fb=(180, 593), label='next reader', max_y=640)
        await asyncio.sleep(1.8)
        await c.click_label('Finish Setup', fb=(180, 593), label='finish setup', max_y=640)
        await asyncio.sleep(2.6)
        await c.shot('g02_map')

        print('== story intro ==', flush=True)
        await c.click_label('The Whispering River', fb=(115, 100), label='story 1')
        await asyncio.sleep(2.0)
        await c.shot('g03_story_intro')

        print('== reader ==', flush=True)
        await c.click_label('Start Reading', fb=(180, 600), label='start reading', max_y=640)
        await asyncio.sleep(2.4)
        await c.shot('g04_reader')

        print('== word panel: a key word ==', flush=True)
        await c.click_label('whispering', label='key word', max_y=560)
        await asyncio.sleep(1.6)
        await c.shot('g05_word_help_key')
        await c.click_label('Got it', fb=(300, 560), label='got it', max_y=620)
        await asyncio.sleep(1.2)

        print('== word panel: an everyday word ==', flush=True)
        for candidate in ['river', 'market', 'village', 'water', 'mother']:
            if await c.click_label(candidate, label='everyday word', max_y=600):
                break
            await asyncio.sleep(0.4)
        await asyncio.sleep(1.6)
        await c.shot('g06_word_help_everyday')
        await c.click_label('Got it', fb=(300, 560), label='got it', max_y=620)
        await asyncio.sleep(1.2)

        print('== activities for the first learner ==', flush=True)
        for _ in range(3):
            await c.click_label('Next', fb=(300, 598), label='next page', max_y=615)
            await asyncio.sleep(1.0)
        await c.click_label('Take Activities', fb=(300, 598), label='take activities', max_y=615)
        await asyncio.sleep(2.2)
        await c.shot('g07_activity_options')
        # Two right, three wrong, so the dashboard has something honest to
        # show and the recommendation has something real to point at.
        plan = [MAIN_IDEA_RIGHT, DETAIL_WRONG, ORDER_WRONG, SENTENCE_RIGHT,
                DETECTIVE_WRONG]
        answered = await answer_activities(c, plan,
                                           shots_prefix='g08_activity_feedback')
        print(f'  answered {answered} activities', flush=True)

        print('== the result ==', flush=True)
        await asyncio.sleep(2.6)
        await c.shot('g09_result')

        print('== progress for the first learner ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/progress'})
        await asyncio.sleep(2.6)
        await c.shot('g10_progress_learner_one')
        # The skill cards, further down the page.
        for _ in range(3):
            await c.wheel(320)
        await asyncio.sleep(1.0)
        await c.shot('g10b_progress_skills')
        for _ in range(2):
            await c.wheel(-320)
        await asyncio.sleep(0.8)

        print('== switch to the second learner ==', flush=True)
        await c.click_label('Maya', label='learner chip', max_y=200)
        await asyncio.sleep(1.4)
        await c.shot('g11_learner_switch')
        await c.click_label('Leo', label='choose Leo', max_y=560)
        await asyncio.sleep(1.4)

        print('== the second learner answers two activities ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/stories'})
        await asyncio.sleep(2.4)
        await c.click_label('The Whispering River', fb=(115, 100), label='story 1')
        await asyncio.sleep(2.0)
        await c.click_label('Start Reading', fb=(180, 600), label='start reading', max_y=640)
        await asyncio.sleep(2.4)
        for _ in range(3):
            await c.click_label('Next', fb=(300, 598), label='next page', max_y=615)
            await asyncio.sleep(1.0)
        await c.click_label('Take Activities', fb=(300, 598), label='take activities', max_y=615)
        await asyncio.sleep(2.2)
        await c.shot('g11b_leo_activity')
        await answer_activities(c, [MAIN_IDEA_RIGHT, DETAIL_RIGHT, ORDER,
                                    SENTENCE_RIGHT, DETECTIVE_WRONG])
        await c.shot('g11c_leo_after')

        print('== progress for the second learner ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/progress'})
        await asyncio.sleep(2.6)
        await c.shot('g12_progress_learner_two')

        print('== the pair view ==', flush=True)
        await c.click_label('The pair', fb=(270, 263), label='pair tab', max_y=320)
        await asyncio.sleep(1.6)
        await c.shot('g13_progress_pair')
        for _ in range(2):
            await c.wheel(320)
        await asyncio.sleep(1.0)
        await c.shot('g13b_pair_learners')

        print('== story match ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/games'})
        await asyncio.sleep(2.6)
        await c.shot('g14_games_hub')
        await c.click_label('Story Match', fb=(180, 320), label='story match',
                            max_y=600, scrolls=2)
        await asyncio.sleep(2.8)
        await c.shot('g15_story_match')
        await c.click_xy(110, 300)
        await asyncio.sleep(0.9)
        await c.click_xy(250, 300)
        await asyncio.sleep(1.2)
        await c.shot('g16_story_match_cards')

        print('== settings ==', flush=True)
        await c.cmd('Page.navigate', {'url': URL + '#/settings'})
        await asyncio.sleep(2.4)
        await c.shot('g17_settings')

        print('== done ==', flush=True)


if __name__ == '__main__':
    asyncio.run(main())
