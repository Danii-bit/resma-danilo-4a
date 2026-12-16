import asyncio, json, urllib.request, sys
sys.path.insert(0, r'C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\review')
from capture_run import Ctl, URL, DEBUG
import websockets

async def main():
    targets = json.loads(urllib.request.urlopen(DEBUG + '/json').read())
    pages = [t for t in targets if t.get('type') == 'page']
    ws_url = pages[0]['webSocketDebuggerUrl']
    async with websockets.connect(ws_url, max_size=64*1024*1024) as ws:
        c = Ctl(ws)
        await c.cmd('Page.enable')
        await c.cmd('Runtime.enable')
        await c.cmd('Emulation.setDeviceMetricsOverride', {'width':390,'height':844,'deviceScaleFactor':2,'mobile':False})
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(6.0)
        await c.js('localStorage.clear()')
        await c.cmd('Page.navigate', {'url': URL})
        await asyncio.sleep(6.0)
        await c.shot('probe_welcome')
        await c.enable_semantics()
        await asyncio.sleep(1.2)
        nodes = await c.nodes('')
        print('nodes:', len(nodes))
        for n in nodes[:50]:
            if n['aria'] or n['text']:
                print(f"  {n['role']:<10} '{(n['aria'] or n['text'])[:70]}' @({n['x']:.0f},{n['y']:.0f}) {n['w']:.0f}x{n['h']:.0f}")
        # try finding the start button specifically
        got = await c.nodes('Start Pair Setup')
        print('Start Pair Setup matches:', len(got))
        for n in got[:5]:
            print('   ->', n['aria'], n['role'], n['x'], n['y'], n['w'], n['h'])

asyncio.run(main())
