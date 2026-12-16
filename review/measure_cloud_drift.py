"""Measure how fast the clouds actually drift across the Adventure Map.

Captures a short sequence of frames of the live map and measures the horizontal
displacement of the sky band between frames, in pixels per second.

The PNG decoding is done here with the standard library only (zlib + the PNG
scanline filters), so no third-party imaging library is needed.

Usage:
    python -m http.server 8080 --bind 127.0.0.1 --directory build\\web
    chrome --remote-debugging-port=9333 --headless=new ...
    python review\\measure_cloud_drift.py
"""
import asyncio
import base64
import json
import os
import struct
import sys
import urllib.request
import zlib

import websockets

BASE = r'C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3'
SHOTS = os.path.join(BASE, 'review', 'screenshots')
URL = 'http://127.0.0.1:8080/'
DEBUG = 'http://127.0.0.1:9333'

FRAME_GAP = 1.0        # seconds between frames
FRAME_COUNT = 4


# --------------------------------------------------------------------------
# A minimal PNG reader (8-bit RGB/RGBA, no interlacing).
# --------------------------------------------------------------------------
def read_png(path):
    with open(path, 'rb') as f:
        data = f.read()
    assert data[:8] == b'\x89PNG\r\n\x1a\n', 'not a png'
    pos = 8
    width = height = bitdepth = colortype = None
    idat = bytearray()
    palette = None
    while pos < len(data):
        length = struct.unpack('>I', data[pos:pos + 4])[0]
        ctype = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if ctype == b'IHDR':
            width, height, bitdepth, colortype = struct.unpack('>IIBB', body[:10])
        elif ctype == b'IDAT':
            idat += body
        elif ctype == b'PLTE':
            palette = body
        elif ctype == b'IEND':
            break
    assert bitdepth == 8, f'unsupported bit depth {bitdepth}'
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[colortype]
    raw = zlib.decompress(bytes(idat))
    stride = width * channels
    out = bytearray(height * stride)
    prev = bytearray(stride)
    i = 0
    for y in range(height):
        f = raw[i]
        i += 1
        line = bytearray(raw[i:i + stride])
        i += stride
        if f == 1:
            for x in range(channels, stride):
                line[x] = (line[x] + line[x - channels]) & 0xFF
        elif f == 2:
            for x in range(stride):
                line[x] = (line[x] + prev[x]) & 0xFF
        elif f == 3:
            for x in range(stride):
                left = line[x - channels] if x >= channels else 0
                line[x] = (line[x] + ((left + prev[x]) >> 1)) & 0xFF
        elif f == 4:
            for x in range(stride):
                a = line[x - channels] if x >= channels else 0
                b = prev[x]
                c = prev[x - channels] if x >= channels else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 0xFF
        out[y * stride:(y + 1) * stride] = line
        prev = line
    return width, height, channels, bytes(out)


def luma(pixels, width, channels, x, y):
    i = (y * width + x) * channels
    return (pixels[i] * 299 + pixels[i + 1] * 587 + pixels[i + 2] * 114) // 1000


def band_rows(path, y0, y1, x0=0, x1=None):
    """Return a window of the picture as a list of rows of luma values."""
    w, h, ch, px = read_png(path)
    y0 = max(0, y0)
    y1 = min(h, y1)
    x0 = max(0, int(x0))
    x1 = w if x1 is None else min(w, int(x1))
    rows = []
    for y in range(y0, y1):
        rows.append([luma(px, w, ch, x, y) for x in range(x0, x1)])
    return rows


def best_shift(a_rows, b_rows, max_shift):
    """The horizontal shift of b that best matches a (negative = b moved left)."""
    width = len(a_rows[0])
    best = (None, None)
    for shift in range(-max_shift, max_shift + 1):
        total = 0
        count = 0
        for a_row, b_row in zip(a_rows, b_rows):
            for x in range(0, width, 3):
                bx = x + shift
                if bx < 0 or bx >= width:
                    continue
                d = a_row[x] - b_row[bx]
                total += d * d
                count += 1
        if count == 0:
            continue
        score = total / count
        if best[1] is None or score < best[1]:
            best = (shift, score)
    return best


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

    async def shot_bytes(self):
        r = await self.cmd('Page.captureScreenshot', {'format': 'png'})
        return base64.b64decode(r['data'])

    async def click_xy(self, x, y, hold=0.4):
        await self.cmd('Input.dispatchMouseEvent', {'type': 'mouseMoved', 'x': x, 'y': y})
        await asyncio.sleep(0.06)
        for t in ('mousePressed', 'mouseReleased'):
            await self.cmd('Input.dispatchMouseEvent', {
                'type': t, 'x': x, 'y': y, 'button': 'left', 'clickCount': 1})
        await asyncio.sleep(hold)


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

        # Walk to the map with a few taps.
        print('== to the map ==', flush=True)
        await c.click_xy(180, 351)     # Start Pair Setup
        await asyncio.sleep(1.4)
        await c.click_xy(180, 517)     # Customize Avatars
        await asyncio.sleep(1.6)
        await c.click_xy(180, 593)     # Next Reader
        await asyncio.sleep(1.6)
        await c.click_xy(180, 593)     # Finish Setup
        await asyncio.sleep(3.0)

        frames = []
        for i in range(FRAME_COUNT):
            data = await c.shot_bytes()
            path = os.path.join(SHOTS, f'cloud_frame_{i}.png')
            with open(path, 'wb') as f:
                f.write(data)
            frames.append(path)
            print(f'  [frame] {i}', flush=True)
            await asyncio.sleep(FRAME_GAP)

        # A window of open sky on the right of the map: below the app bar,
        # above the mountains, and clear of the pulsing glow on the current
        # location (which sits on the left).
        w, h, ch, _ = read_png(frames[0])
        y0 = int(h * 0.10)
        y1 = int(h * 0.21)
        x0 = int(w * 0.56)
        x1 = int(w * 0.98)
        max_shift = int(w * 0.45)

        print(f'\nmeasuring open sky (x {x0}..{x1}, y {y0}..{y1} of {w}x{h})')
        print(f'frames {FRAME_GAP:.1f}s apart, up to {max_shift}px of travel\n')
        speeds = []
        for i in range(len(frames) - 1):
            a = band_rows(frames[i], y0, y1, x0, x1)
            b = band_rows(frames[i + 1], y0, y1, x0, x1)
            shift, score = best_shift(a, b, max_shift)
            px_per_s = shift / FRAME_GAP if shift is not None else 0
            speeds.append(px_per_s)
            print(f'  frame {i} -> {i + 1}: drift {shift:+d} px '
                  f'({px_per_s:+.1f} px/s), match error {score:.1f}')
        if speeds:
            avg = sum(speeds) / len(speeds)
            print(f'\n  average cloud drift: {avg:+.1f} px/s')
            print(f'  a cloud would cross a {w}px screen in '
                  f'{abs(w / avg) if avg else float("inf"):.0f}s')
        print('\nframes written to review/screenshots/cloud_frame_*.png')


if __name__ == '__main__':
    asyncio.run(main())
