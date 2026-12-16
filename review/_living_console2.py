"""Dump the full boot exception from the Flutter web app."""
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
        counter = 0
        pending = {}

        async def read_until(want_id):
            while True:
                raw = await ws.recv()
                msg = json.loads(raw)
                if msg.get('id') == want_id:
                    return msg
                method = msg.get('method', '')
                if method == 'Runtime.exceptionThrown':
                    print('EXCEPTION FULL')
                    print(json.dumps(msg['params']['exceptionDetails'], indent=2)[:6000])
                elif method == 'Runtime.consoleAPICalled':
                    args = msg['params'].get('args', [])
                    print('CONSOLE', msg['params'].get('type'),
                          [a.get('value', a.get('description', '')) for a in args])
                elif method == 'Log.entryAdded':
                    print('LOG', json.dumps(msg['params']['entry'])[:1500])

        async def cmd(method, params=None):
            nonlocal counter
            counter += 1
            await ws.send(json.dumps({'id': counter, 'method': method, 'params': params or {}}))
            return await read_until(counter)

        await cmd('Page.enable')
        await cmd('Runtime.enable')
        await cmd('Log.enable')
        await cmd('Emulation.setEmulatedMedia', {
            'features': [{'name': 'prefers-reduced-motion', 'value': 'no-preference'}]})
        print('NAVIGATE')
        await cmd('Page.navigate', {'url': URL})
        print('waiting 14s for boot...')
        deadline = asyncio.get_event_loop().time() + 14
        while asyncio.get_event_loop().time() < deadline:
            try:
                raw = await asyncio.wait_for(ws.recv(), timeout=0.3)
            except asyncio.TimeoutError:
                continue
            msg = json.loads(raw)
            method = msg.get('method', '')
            if method == 'Runtime.exceptionThrown':
                print('EXCEPTION FULL')
                print(json.dumps(msg['params']['exceptionDetails'], indent=2)[:8000])
            elif method == 'Runtime.consoleAPICalled':
                args = msg['params'].get('args', [])
                print('CONSOLE', msg['params'].get('type'),
                      [a.get('value', a.get('description', '')) for a in args])
            elif method == 'Log.entryAdded':
                print('LOG', json.dumps(msg['params']['entry'])[:1500])
        r = await cmd('Runtime.evaluate', {
            'expression': "JSON.stringify({glass: !!document.querySelector('flt-glass-pane'),"
                          " canvases: document.querySelectorAll('canvas').length,"
                          " boot: !!document.getElementById('boot'),"
                          " body: document.body.innerText.slice(0,200)})",
            'returnByValue': True})
        print('STATE', r['result']['result'].get('value'))


if __name__ == '__main__':
    asyncio.run(main())
