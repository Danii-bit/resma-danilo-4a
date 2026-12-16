import asyncio
import json
import urllib.request

import websockets

DEBUG = 'http://127.0.0.1:9334'


async def main():
    pages = [t for t in json.loads(urllib.request.urlopen(DEBUG + '/json').read())
             if t.get('type') == 'page']
    async with websockets.connect(pages[0]['webSocketDebuggerUrl'],
                                  max_size=64 * 1024 * 1024) as ws:
        async def call(i, method, params=None):
            await ws.send(json.dumps({'id': i, 'method': method, 'params': params or {}}))
            while True:
                msg = json.loads(await ws.recv())
                if msg.get('id') == i:
                    return msg

        await call(1, 'Runtime.enable')
        expr = r"""
        (function(){
          const out = {};
          for (const [k, v] of Object.entries(localStorage)) {
            let decoded;
            try { decoded = JSON.parse(v); } catch (e) { decoded = 'PARSE_ERROR:' + String(e); }
            out[k] = {rawHead: v.slice(0, 60), decodedType: typeof decoded,
                      decodedHead: typeof decoded === 'string' ? decoded.slice(0, 60) : String(decoded).slice(0, 60)};
          }
          return JSON.stringify(out);
        })()
        """
        r = await call(2, 'Runtime.evaluate', {
            'expression': expr, 'returnByValue': True, 'awaitPromise': True})
        print(json.dumps(json.loads(r['result']['result']['value']), indent=2))


asyncio.run(main())
