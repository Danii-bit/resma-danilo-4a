"""Capture genuine browser evidence for the Q-Tales living Adventure Map.

The script drives the release web build in headless Chrome over the DevTools
protocol. It seeds a real Partner Mode save, opens the map, and records:

  * stills at 320x568, 360x640, 390x844 and 430x932 (2x device pixels);
  * a second still 3.2 s later at each size, plus measured pixel diffs;
  * a screencast of the map, assembled into a GIF and a WebM;
  * the reduced-motion state, where two frames 3.2 s apart must be identical;
  * real taps on an available and a locked destination;
  * the preserved one-time 1 -> 2 avatar travel and its arrival toast.

Everything is captured from the running app. Nothing is composited by hand.

Usage:
    flutter build web --release
    python -m http.server 8765 --bind 127.0.0.1 --directory build\\web
    chrome --headless=new --remote-debugging-port=9334 ...
    python review\\living_map_evidence.py [phase ...]

Phases: stills, motion, reduced, interactions, travel, all (default).
"""
import asyncio
import base64
import copy
import hashlib
import io
import json
import math
import os
import re
import sys
import time
import urllib.request

import numpy as np
import websockets
from PIL import Image, ImageChops, ImageDraw, ImageFont

BASE = r'C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3'
OUT = os.path.join(BASE, 'review', 'QTALES_LIVING_ADVENTURE_MAP')
URL = 'http://127.0.0.1:8765/'
DEBUG = 'http://127.0.0.1:9334'
ARTWORK = os.path.join(BASE, 'assets', 'map', 'countryside_adventure_map.png')
SIZES = [(320, 568), (360, 640), (390, 844), (430, 932)]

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

NORMAL_MEDIA = [{'name': 'prefers-reduced-motion', 'value': 'no-preference'}]
REDUCED_MEDIA = [{'name': 'prefers-reduced-motion', 'value': 'reduce'}]

SEED_JSON = json.dumps(SEED, separators=(',', ':'))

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
      nodes.push({
        aria: el.getAttribute('aria-label') || '',
        role: el.getAttribute('role') || '',
        text: (el.childElementCount === 0 ? (el.textContent || '') : '').trim(),
        x: r.x + r.width / 2, y: r.y + r.height / 2,
        w: r.width, h: r.height});
    }
    for (const el of root.querySelectorAll('*')){
      if (el.shadowRoot) scan(el.shadowRoot);
    }
  }
  scan(document);
  return JSON.stringify(nodes);
})()
"""

ERROR_CATCHER = r"""
(function(){
  window.__qtalesErrors = [];
  window.addEventListener('error', function(e){
    window.__qtalesErrors.push('error: ' + String(e.message || e.error));
  });
  window.addEventListener('unhandledrejection', function(e){
    window.__qtalesErrors.push('rejection: ' + String(e.reason));
  });
  const ce = console.error.bind(console);
  console.error = function(){
    window.__qtalesErrors.push('console: ' +
      Array.prototype.map.call(arguments, String).join(' '));
    ce.apply(null, arguments);
  };
})();
"""


class Ctl:
    def __init__(self, ws):
        self.ws = ws
        self._id = 0

    async def send(self, method, params=None):
        self._id += 1
        await self.ws.send(json.dumps(
            {'id': self._id, 'method': method, 'params': params or {}}))
        return self._id

    async def cmd(self, method, params=None):
        want = await self.send(method, params)
        while True:
            msg = json.loads(await self.ws.recv())
            if msg.get('id') == want:
                if 'error' in msg:
                    raise RuntimeError(f"{method}: {msg['error']}")
                return msg.get('result', {})

    async def js(self, expr):
        r = await self.cmd('Runtime.evaluate', {
            'expression': expr, 'returnByValue': True, 'awaitPromise': True})
        result = r.get('result', {})
        if result.get('subtype') == 'error':
            raise RuntimeError(result.get('description', 'javascript error'))
        return result.get('value')

    async def shot_bytes(self):
        r = await self.cmd('Page.captureScreenshot', {'format': 'png'})
        return base64.b64decode(r['data'])

    async def shot(self, path):
        data = await self.shot_bytes()
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'wb') as f:
            f.write(data)
        print(f'  [shot] {os.path.basename(path)} ({len(data)} bytes)',
              flush=True)
        return path

    async def set_viewport(self, width, height, scale=2):
        await self.cmd('Emulation.setDeviceMetricsOverride', {
            'width': width, 'height': height,
            'deviceScaleFactor': scale, 'mobile': False})

    async def set_media(self, reduced):
        # Chrome ignores the feature list unless the media value is sent too.
        await self.cmd('Emulation.setEmulatedMedia', {
            'media': '',
            'features': REDUCED_MEDIA if reduced else NORMAL_MEDIA})

    async def click(self, x, y, settle=0.45):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.06)
        for kind in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': kind, 'x': x, 'y': y,
                'button': 'left', 'clickCount': 1})
        await asyncio.sleep(settle)

    async def wheel(self, dy, x, y, settle=0.8):
        await self.cmd('Input.dispatchMouseEvent', {
            'type': 'mouseWheel', 'x': x, 'y': y,
            'deltaX': 0, 'deltaY': dy})
        await asyncio.sleep(settle)

    async def nodes(self):
        raw = await self.js(SCAN)
        try:
            return json.loads(raw or '[]')
        except Exception:
            return []


# --------------------------------------------------------------------------
# Browser helpers
# --------------------------------------------------------------------------
async def wait_until(c, expr, timeout=20.0, interval=0.2):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        try:
            if await c.js(expr):
                return True
        except RuntimeError:
            pass
        await asyncio.sleep(interval)
    return False


async def wait_for_app(c, timeout=40.0):
    ok = await wait_until(
        c,
        "document.getElementById('boot') === null && "
        "!!document.querySelector('flt-glass-pane')",
        timeout=timeout)
    if not ok:
        raise RuntimeError('the Flutter app did not reach its first frame')
    await asyncio.sleep(0.6)


def seed_script(seen_travels):
    data = copy.deepcopy(SEED)
    data['team']['seen_map_travels'] = list(seen_travels)
    text = json.dumps(data, separators=(',', ':'))
    literal = json.dumps(text)
    return (
        "localStorage.clear();"
        f"localStorage.setItem('flutter.qtales_save.raw', JSON.stringify({literal}));"
        f"localStorage.setItem('flutter.qtales_save_backup.raw', JSON.stringify({literal}));"
    )


async def enable_semantics(c):
    result = await c.js(ENABLE_SEMANTICS)
    if result != 'clicked':
        await c.js(r"""
        (function(){
          const host = document.querySelector('flt-semantics-host');
          if (host) { host.style.display = 'block'; return 'forced'; }
          return 'missing';
        })()
        """)
    await asyncio.sleep(0.7)


async def find_nodes(c, needle=None, role=None, timeout=8.0):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        nodes = await c.nodes()
        found = []
        for n in nodes:
            hay = (n['aria'] + ' ' + n['text']).lower()
            if needle and needle.lower() not in hay:
                continue
            if role and n['role'] != role:
                continue
            found.append(n)
        if found:
            return found
        await asyncio.sleep(0.25)
    return []


async def page_text(c):
    """All text the semantics tree currently exposes."""
    raw = await c.js(
        "(function(){const h=document.querySelector('flt-semantics-host');"
        "return (h ? h.textContent : document.body.innerText) || '';})()")
    return raw or ''


async def semantics_text(c):
    """Visible text plus aria labels, with whitespace normalised."""
    parts = [await page_text(c)]
    for n in await c.nodes():
        parts.append(n.get('aria') or '')
        parts.append(n.get('text') or '')
    return ' '.join(' '.join(parts).split())


async def open_map(c, reduced=False, seen=('1->2',), width=390, height=844,
                   settle=1.6):
    """Reload with a fresh seeded save and walk to the adventure map."""
    await c.set_media(reduced)
    await c.set_viewport(width, height)
    await c.js(seed_script(seen))
    await c.cmd('Page.navigate', {'url': URL})
    await wait_for_app(c)
    await enable_semantics(c)

    start = await find_nodes(c, needle='start', role='button', timeout=6.0)
    if not start:
        buttons = await find_nodes(c, role='button', timeout=3.0)
        start = [n for n in buttons if n['w'] > 140]
    if not start:
        raise RuntimeError('no Start button on the welcome screen')
    button = max(start, key=lambda n: n['w'] * n['h'])
    await c.click(button['x'], button['y'], settle=1.2)

    markers = await find_nodes(c, needle='story 1:', role='button', timeout=12.0)
    if not markers:
        raise RuntimeError('the adventure map did not expose its markers')
    await asyncio.sleep(settle)
    return await marker_nodes(c)


async def marker_nodes(c):
    nodes = await c.nodes()
    out = {}
    for n in nodes:
        if n.get('role') != 'button':
            continue
        label = n.get('aria') or n.get('text') or ''
        m = re.match(r'Story\s+(\d+):', label, re.IGNORECASE)
        if m:
            out[int(m.group(1))] = n
    return out


def measure_stage(markers):
    """Recover the artwork rectangle from the marker semantics centres.

    The map's semantics box is 64x64 with its centre 8 CSS px above the
    destination centre, and every destination sits at a known normalised
    artwork coordinate.
    """
    known = {
        1: (0.217, 0.236), 2: (0.774, 0.252), 3: (0.264, 0.412),
        4: (0.731, 0.434), 5: (0.243, 0.619), 6: (0.743, 0.633),
        7: (0.266, 0.819), 8: (0.740, 0.827),
    }
    pairs = [(known[i], n) for i, n in markers.items()
             if i in known and n['w'] >= 32 and n['h'] >= 32]
    if len(pairs) < 3:
        raise RuntimeError(f'only {len(pairs)} markers fully visible; cannot measure')
    xs = [p[0][0] for p in pairs]
    ys = [p[0][1] for p in pairs]
    xvals = [p[1]['x'] for p in pairs]
    yvals = [p[1]['y'] + 8 for p in pairs]
    nx = sum(xs) / len(xs)
    ny = sum(ys) / len(ys)
    sx = sum(xvals) / len(xvals)
    sy = sum(yvals) / len(yvals)
    width = (sum((a - nx) * (b - sx) for a, b in zip(xs, xvals)) /
             sum((a - nx) ** 2 for a in xs))
    height = (sum((a - ny) * (b - sy) for a, b in zip(ys, yvals)) /
              sum((a - ny) ** 2 for a in ys))
    left = sx - width * nx
    top = sy - height * ny
    aspect = width / height
    if abs(aspect - 941 / 1672) > 0.02:
        raise RuntimeError(f'measured stage aspect {aspect:.3f} is not the artwork')
    return {'left': left, 'top': top, 'width': width, 'height': height}


# --------------------------------------------------------------------------
# Image helpers
# --------------------------------------------------------------------------
def font(size=15):
    for name in ('arial.ttf', 'segoeui.ttf', 'DejaVuSans.ttf'):
        try:
            return ImageFont.truetype(name, size)
        except Exception:
            continue
    return ImageFont.load_default()


def save_pair(a_path, b_path, out_path, box, title, scale=2.0, gap=10,
              right='3.2 s later'):
    a = Image.open(a_path).convert('RGB').crop(box)
    b = Image.open(b_path).convert('RGB').crop(box)
    w, h = a.size
    if scale != 1.0:
        a = a.resize((max(1, int(w * scale)), max(1, int(h * scale))),
                     Image.LANCZOS)
        b = b.resize((max(1, int(w * scale)), max(1, int(h * scale))),
                     Image.LANCZOS)
    label_h = 26
    out = Image.new('RGB', (a.width * 2 + gap, a.height + label_h),
                    (245, 245, 240))
    out.paste(a, (0, label_h))
    out.paste(b, (a.width + gap, label_h))
    d = ImageDraw.Draw(out)
    d.text((3, 4), title, fill=(20, 20, 20), font=font(14))
    d.text((a.width + gap + 3, 4), right, fill=(20, 20, 20),
           font=font(14))
    out.save(out_path)
    print(f'  [pair] {os.path.basename(out_path)}', flush=True)


def stage_box(stage, norm, image_size, scale):
    """Normalised artwork region -> device-pixel box in the screenshot."""
    w, h = image_size
    x0 = (stage['left'] + stage['width'] * norm[0]) * scale
    y0 = (stage['top'] + stage['height'] * norm[1]) * scale
    x1 = (stage['left'] + stage['width'] * norm[2]) * scale
    y1 = (stage['top'] + stage['height'] * norm[3]) * scale
    return (int(max(0, x0)), int(max(0, y0)),
            int(min(w, x1)), int(min(h, y1)))


def diff_stats(a_path, b_path):
    a = np.asarray(Image.open(a_path).convert('RGB')).astype(np.int16)
    b = np.asarray(Image.open(b_path).convert('RGB')).astype(np.int16)
    delta = np.abs(a - b).max(axis=2)
    changed = delta > 6
    count = int(changed.sum())
    total = int(delta.size)
    stats = {
        'changed_pixels': count,
        'total_pixels': total,
        'changed_percent': round(100.0 * count / total, 3),
        'max_delta': int(delta.max()),
    }
    if count:
        ys, xs = np.nonzero(changed)
        stats['bbox'] = [int(xs.min()), int(ys.min()),
                         int(xs.max()), int(ys.max())]
    else:
        stats['bbox'] = None
    return stats, delta


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest().upper()


# --------------------------------------------------------------------------
# Phases
# --------------------------------------------------------------------------
async def phase_stills(c):
    print('== stills and motion pairs ==', flush=True)
    report = {'sizes': {}, 'artwork_sha256': sha256_file(ARTWORK)}
    for (w, h) in SIZES:
        print(f'-- {w}x{h}', flush=True)
        markers = await open_map(c, seen=('1->2',), width=w, height=h,
                                 settle=2.0)
        stage = measure_stage(markers)
        a = os.path.join(OUT, f'map_{w}x{h}.png')
        b = os.path.join(OUT, f'map_{w}x{h}_plus3s.png')
        await c.shot(a)
        await asyncio.sleep(3.2)
        await c.shot(b)
        stats, delta = diff_stats(a, b)
        report['sizes'][f'{w}x{h}'] = {
            'stage_css': {k: round(v, 2) for k, v in stage.items()},
            'markers': {str(i): [round(n['x'], 1), round(n['y'] + 8, 1)]
                        for i, n in sorted(markers.items())},
            'diff': stats,
            'sha256_a': sha256_file(a),
            'sha256_b': sha256_file(b),
        }
        if (w, h) == (390, 844):
            vis = np.clip(delta * 12, 0, 255).astype(np.uint8)
            Image.fromarray(vis).save(os.path.join(
                OUT, 'motion_diff_390x844.png'))
            for name, norm in [
                ('river', (0.00, 0.29, 0.42, 0.63)),
                ('sky', (0.18, 0.012, 0.985, 0.145)),
                ('palm_left', (0.00, 0.11, 0.19, 0.305)),
                ('banana_left', (0.00, 0.69, 0.20, 0.90)),
                ('garden', (0.84, 0.545, 0.995, 0.625)),
            ]:
                box = stage_box(stage, norm, Image.open(a).size, 2)
                save_pair(a, b, os.path.join(
                    OUT, f'detail_{name}_390x844.png'), box,
                    f'{name} detail (390x844 @2x)')

        # The approved layout intentionally scales the map up and scrolls on
        # short phones. Photograph the lower platforms too, so the evidence
        # covers the whole artwork rather than only the first screenful.
        if w <= 360:
            await c.wheel(600, w / 2, h * 0.55, settle=1.0)
            sa = os.path.join(OUT, f'map_{w}x{h}_scrolled.png')
            await c.shot(sa)
            markers_scrolled = await marker_nodes(c)
            await asyncio.sleep(3.2)
            sb = os.path.join(OUT, f'map_{w}x{h}_scrolled_plus3s.png')
            await c.shot(sb)
            stats2, _ = diff_stats(sa, sb)
            scrolled = {
                'diff': stats2,
                'markers': {str(i): [round(n['x'], 1), round(n['y'] + 8, 1)]
                            for i, n in sorted(markers_scrolled.items())},
            }
            try:
                scrolled['stage_css'] = {
                    k: round(v, 2)
                    for k, v in measure_stage(markers_scrolled).items()}
            except RuntimeError as exc:
                scrolled['stage_error'] = str(exc)
            report['sizes'][f'{w}x{h}']['scrolled'] = scrolled
        report['sizes'][f'{w}x{h}']['marker_count'] = len(markers)
    with open(os.path.join(OUT, 'motion_stats.json'), 'w', encoding='utf-8') as f:
        json.dump(report, f, indent=2)
    print('  wrote motion_stats.json', flush=True)
    return report


async def phase_reduced(c):
    print('== reduced motion ==', flush=True)
    await open_map(c, reduced=True, seen=('1->2',), settle=2.0)
    a = os.path.join(OUT, 'reduced_motion_390x844_a.png')
    b = os.path.join(OUT, 'reduced_motion_390x844_b.png')
    await c.shot(a)
    await asyncio.sleep(3.2)
    await c.shot(b)
    stats, delta = diff_stats(a, b)
    identical = stats['changed_pixels'] == 0
    vis = np.clip(delta * 12, 0, 255).astype(np.uint8)
    Image.fromarray(vis).save(os.path.join(
        OUT, 'reduced_motion_390x844_diff.png'))
    data = {
        'prefers_reduced_motion': True,
        'identical_frames': identical,
        'diff': stats,
        'sha256_a': sha256_file(a),
        'sha256_b': sha256_file(b),
    }
    with open(os.path.join(OUT, 'reduced_motion_stats.json'), 'w',
              encoding='utf-8') as f:
        json.dump(data, f, indent=2)
    print(f'  identical: {identical}; diff={stats}', flush=True)
    await c.set_media(False)
    return data


async def phase_interactions(c):
    print('== interactions ==', flush=True)
    checks = {}
    markers = await open_map(c, seen=('1->2',), settle=1.4)
    two = markers.get(2)
    if not two:
        raise RuntimeError('Story 2 marker missing')
    await c.click(two['x'], two['y'] + 8, settle=2.2)
    await c.shot(os.path.join(OUT, 'map_session2_intro_390x844.png'))
    intro_text = await semantics_text(c)
    checks['available_story_2_opens_intro'] = (
        'The Helpful Neighbors' in intro_text)
    checks['available_story_2_route_seen'] = 'Session 2 of 8' in intro_text
    checks['available_story_2_node_count'] = len(await c.nodes())

    markers = await open_map(c, seen=('1->2',), settle=1.4)
    three = markers.get(3)
    if not three:
        raise RuntimeError('Story 3 marker missing')
    await c.click(three['x'], three['y'] + 8, settle=1.4)
    await c.shot(os.path.join(OUT, 'map_locked_story3_390x844.png'))
    dialog_text = await semantics_text(c)
    checks['locked_story_3_shows_explanation'] = (
        'Story 3 is locked' in dialog_text)
    checks['locked_story_3_mentions_threshold'] = '80%' in dialog_text
    checks['locked_story_3_mentions_recovery'] = (
        'practise' in dialog_text.lower())
    with open(os.path.join(OUT, 'interaction_checks.json'), 'w',
              encoding='utf-8') as f:
        json.dump(checks, f, indent=2)
    print(f'  {checks}', flush=True)
    return checks


async def phase_travel(c):
    print('== preserved 1 -> 2 travel ==', flush=True)
    markers = await open_map(c, seen=(), settle=0.6)
    mid = os.path.join(OUT, 'map_travel_390x844.png')
    await c.shot(mid)

    # Wait for the real arrival toast rather than guessing at the animation
    # timing, then photograph it while it is still on screen.
    async def has_text(needle, timeout=9.0):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            if needle.lower() in (await semantics_text(c)).lower():
                return True
            await asyncio.sleep(0.2)
        return False

    toast = await has_text('We made it!')
    arrival_text = await semantics_text(c)
    arrival = os.path.join(OUT, 'map_arrival_390x844.png')
    await c.shot(arrival)
    await asyncio.sleep(1.8)
    done = os.path.join(OUT, 'map_travel_complete_390x844.png')
    await c.shot(done)
    checks = {
        'mid_travel_markers_present': len(markers) >= 2,
        'arrival_toast_seen': toast,
        'destination_ready_text_seen':
            'Story 2 is ready to explore.' in arrival_text,
        'marker_count_after_travel': len(await marker_nodes(c)),
    }
    with open(os.path.join(OUT, 'travel_checks.json'), 'w',
              encoding='utf-8') as f:
        json.dump(checks, f, indent=2)
    print(f'  {checks}', flush=True)
    return checks


async def phase_motion(c):
    print('== screencast of the living map ==', flush=True)
    markers = await open_map(c, seen=('1->2',), settle=1.8)
    stage = measure_stage(markers)
    await c.send('Page.startScreencast', {
        'format': 'jpeg', 'quality': 92,
        'maxWidth': 780, 'maxHeight': 1688, 'everyNthFrame': 1})
    frames = []
    started = time.monotonic()
    deadline = started + 8.0
    while time.monotonic() < deadline:
        try:
            raw = await asyncio.wait_for(c.ws.recv(), timeout=1.0)
        except asyncio.TimeoutError:
            continue
        msg = json.loads(raw)
        if msg.get('method') != 'Page.screencastFrame':
            continue
        params = msg['params']
        data = base64.b64decode(params['data'])
        frames.append((params['metadata'].get('timestamp', time.time()), data))
        await c.ws.send(json.dumps({
            'id': 900000 + len(frames), 'method': 'Page.screencastFrameAck',
            'params': {'sessionId': params['sessionId']}}))
    await c.cmd('Page.stopScreencast')
    print(f'  captured {len(frames)} screencast frames', flush=True)
    if len(frames) < 4:
        raise RuntimeError('screencast produced too few frames')

    raw_dir = os.path.join(OUT, '_recording_frames')
    os.makedirs(raw_dir, exist_ok=True)
    decoded = []
    for i, (ts, data) in enumerate(frames):
        path = os.path.join(raw_dir, f'frame_{i:04d}.jpg')
        with open(path, 'wb') as f:
            f.write(data)
        decoded.append((ts - frames[0][0], path))

    with Image.open(decoded[0][1]) as first_image:
        fw, fh = first_image.size
    scale_x = fw / 390.0
    scale_y = fh / 844.0
    crop = (int(stage['left'] * scale_x), int(stage['top'] * scale_y),
            int((stage['left'] + stage['width']) * scale_x),
            int((stage['top'] + stage['height']) * scale_y))

    # Resample the real screencast onto a 100 ms grid for the GIF.
    duration = decoded[-1][0]
    gif_frames = []
    gif_durations = []
    t = 0.0
    index = 0
    target_w = 390
    while t <= duration:
        while index + 1 < len(decoded) and decoded[index + 1][0] <= t:
            index += 1
        with Image.open(decoded[index][1]) as source:
            img = source.convert('RGB').crop(crop)
        gif_w = target_w
        gif_h = round(gif_w * (crop[3] - crop[1]) / (crop[2] - crop[0]))
        gif_frames.append(img.resize((gif_w, gif_h), Image.LANCZOS)
                          .quantize(colors=128, method=Image.MEDIANCUT))
        gif_durations.append(100)
        t += 0.1
    img.close()
    gif_path = os.path.join(OUT, 'living_map_390x844.gif')
    gif_frames[0].save(
        gif_path, save_all=True, append_images=gif_frames[1:],
        duration=gif_durations, loop=0, optimize=True, disposal=2)
    with Image.open(gif_path) as saved:
        saved_gif_frames = getattr(saved, 'n_frames', len(gif_frames))
    print(f'  [gif] {os.path.basename(gif_path)} '
          f'({saved_gif_frames} frames, {os.path.getsize(gif_path)} bytes)',
          flush=True)

    # A four-panel contact sheet so the recording can be checked at a glance.
    sheet_frame = gif_frames[0].convert('RGB')
    fw2, fh2 = sheet_frame.size
    sheet = Image.new('RGB', (fw2 * 2 + 12, fh2 * 2 + 12), (245, 245, 240))
    for idx, fraction in enumerate((0.0, 0.33, 0.66, 1.0)):
        pick = min(len(gif_frames) - 1, round(fraction * (len(gif_frames) - 1)))
        sheet.paste(gif_frames[pick].convert('RGB'),
                    ((idx % 2) * (fw2 + 12), (idx // 2) * (fh2 + 12)))
        label = f'{pick * 0.1:.1f} s'
        ImageDraw.Draw(sheet).text(
            ((idx % 2) * (fw2 + 12) + 6, (idx // 2) * (fh2 + 12) + 4),
            label, fill=(20, 20, 20), font=font(13))
    sheet.save(os.path.join(OUT, 'recording_sample_frames.png'))
    print('  [sheet] recording_sample_frames.png', flush=True)

    # A fixed 12 fps WebM from the same frames, using OpenCV's FFmpeg writer.
    try:
        import cv2
        webm_path = os.path.join(OUT, 'living_map_390x844.webm')
        fps = 12
        writer = cv2.VideoWriter(
            webm_path, cv2.VideoWriter_fourcc(*'VP80'), fps,
            (target_w, gif_frames[0].height))
        if writer.isOpened():
            for i in range(int(duration * fps) + 1):
                tt = i / fps
                j = 0
                while j + 1 < len(decoded) and decoded[j + 1][0] <= tt:
                    j += 1
                with Image.open(decoded[j][1]) as source:
                    img = source.convert('RGB').crop(crop)
                img = img.resize(gif_frames[0].size, Image.LANCZOS)
                writer.write(cv2.cvtColor(np.asarray(img), cv2.COLOR_RGB2BGR))
            writer.release()
            if os.path.exists(webm_path) and os.path.getsize(webm_path) > 1000:
                print(f'  [webm] {os.path.basename(webm_path)} '
                      f'({os.path.getsize(webm_path)} bytes)', flush=True)
            else:
                print('  [webm] writer produced no usable file', flush=True)
        else:
            writer.release()
            print('  [webm] writer unavailable', flush=True)
    except Exception as exc:
        print(f'  [webm] skipped: {exc}', flush=True)

    meta = {
        'screencast_frames': len(decoded),
        'screencast_seconds': round(duration, 3),
        'frame_size': [fw, fh],
        'artwork_crop_device_px': list(crop),
        'gif_frames': saved_gif_frames,
        'gif_frame_ms': 100,
        'webm_fps': 12,
        'note': 'Frames are genuine CDP screencast captures of the release '
                'web build; the GIF/WebM are resampled for playback.',
    }
    with open(os.path.join(OUT, 'recording_metadata.json'), 'w',
              encoding='utf-8') as f:
        json.dump(meta, f, indent=2)
    for _, path in decoded:
        try:
            os.remove(path)
        except OSError:
            pass
    try:
        os.rmdir(raw_dir)
    except OSError:
        pass
    return meta


# --------------------------------------------------------------------------
async def run(phases):
    os.makedirs(OUT, exist_ok=True)
    pages = [t for t in json.loads(urllib.request.urlopen(DEBUG + '/json').read())
             if t.get('type') == 'page']
    if not pages:
        raise RuntimeError('no Chrome page target')
    async with websockets.connect(pages[0]['webSocketDebuggerUrl'],
                                  max_size=128 * 1024 * 1024) as ws:
        c = Ctl(ws)
        await c.cmd('Page.enable')
        await c.cmd('Runtime.enable')
        await c.cmd('Network.enable')
        await c.cmd('Network.setCacheDisabled', {'cacheDisabled': True})
        await c.cmd('Page.addScriptToEvaluateOnNewDocument',
                    {'source': ERROR_CATCHER})
        await c.cmd('Page.navigate', {'url': URL})
        await wait_for_app(c)

        if 'stills' in phases:
            await phase_stills(c)
        if 'reduced' in phases:
            await phase_reduced(c)
        if 'interactions' in phases:
            await phase_interactions(c)
        if 'travel' in phases:
            await phase_travel(c)
        if 'motion' in phases:
            await phase_motion(c)

        errors = await c.js('JSON.stringify(window.__qtalesErrors || [])')
        errors = json.loads(errors or '[]')
        with open(os.path.join(OUT, 'browser_errors.json'), 'w',
                  encoding='utf-8') as f:
            json.dump(errors, f, indent=2)
        print(f'== browser errors: {len(errors)} ==', flush=True)
        for e in errors[:20]:
            print('  ', e, flush=True)


if __name__ == '__main__':
    wanted = sys.argv[1:] or ['all']
    if wanted == ['all']:
        wanted = ['stills', 'reduced', 'interactions', 'travel', 'motion']
    asyncio.run(run(wanted))
