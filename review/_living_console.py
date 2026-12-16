"""Read the browser console and WebGL capability while the app boots."""
import asyncio
import json
import urllib.request

import websockets

DEBUG = 'http://127.0.0.1:9334'
URL = 'http://127.0.0.1:8765/'


async def main():
    pages = [t for t in json.loads(urllib.request.urlopen(DEBUG + '/json').read())
             if t.get('type') == 'page']
    async with websockets.connect(pages[0]['webSocketDebuggerUrl'],
                                  max_size=64 * 1024 * 1024) as ws:
        mid = 0

        async def send(method, params=None):
            nonlocal mid
            mid += 1
            await ws.send(json.dumps({'id': mid, 'method': method, 'params': params or {}}))
            return mid

        async def wait_id(want):
            while True:
                msg = json.loads(await ws.recv())
                if msg.get('id') == want:
                    return msg
                ev = msg.get('method', '')
                if ev == 'Runtime.consoleAPICalled':
                    args = ' '.join(str(a.get('value', a.get('description', '')))
                                    for a in msg['params'].get('args', []))
                    print('CONSOLE', msg['params'].get('type'), args)
                elif ev == 'Runtime.exceptionThrown':
                    d = msg['params']['exceptionDetails']
                    print('EXCEPTION', d.get('text'), d.get('exception', {}).get('description', ''))
                elif ev == 'Log.entryAdded':
                    e = msg['params']['entry']
                    print('LOG', e.get('level'), e.get('text'), e.get('url', ''))
                elif ev == 'Page.loadEventFired':
                    print('LOAD')

        await wait_id(await send('Page.enable'))
        await wait_id(await send('Runtime.enable'))
        await wait_id(await send('Log.enable'))

        rid = await send('Runtime.evaluate', {
            'expression': "JSON.stringify({"
                          "webgl2: !!document.createElement('canvas').getContext('webgl2'),"
                          "webgl: !!document.createElement('canvas').getContext('webgl'),"
                          "ua: navigator.userAgent})",
            'returnByValue': True,
        })
        print('GL', (await wait_id(rid))['result']['result'].get('value'))

        rid = await send('Page.navigate', {'url': URL})
        for _ in range(120):
            try:
                msg = await asyncio.wait_for(ws.recv(), timeout=0.25)
            except asyncio.TimeoutError:
                continue
            if msg.get('id') == rid:
                break
            ev = msg.get('method', '')
            if ev == 'Runtime.consoleAPICalled':
                args = ' '.join(str(a.get('value', a.get('description', '')))
                                for a in msg['params'].get('args', []))
                print('CONSOLE', msg['params'].get('type'), args)
            elif ev == 'Runtime.exceptionThrown':
                d = msg['params']['exceptionDetails']
                print('EXCEPTION', d.get('text'), d.get('exception', {}).get('description', ''))
            elif ev == 'Log.entryAdded':
                e = msg['params']['entry']
                print('LOG', e.get('level'), e.get('text'), e.get('url', ''))

        print('waiting 12s...')
        await asyncio.sleep(12)
        rid = await send('Runtime.evaluate', {
            'expression': "JSON.stringify({glass: !!document.querySelector('flt-glass-pane'),"
                          " scene: !!document.querySelector('flt-scene-host'),"
                          " canvases: document.querySelectorAll('canvas').length,"
                          " boot: !!document.getElementById('boot')})",
            'returnByValue': True,
        })
        print('STATE', (await wait_id(rid))['result']['result'].get('value'))


if __name__ == '__main__':
    asyncio.run(main())
