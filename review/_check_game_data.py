import json, glob
for f in sorted(glob.glob('assets/sessions/*.json')):
    d = json.load(open(f, encoding='utf-8'))
    gc = d.get('game_content', {})
    dg = d.get('designated_game', '')
    block = gc.get(dg, {})
    if isinstance(block, list):
        block = block[0] if block else {}
    print(f'--- S{d["id"]} {dg} ---')
    for key in ['questions', 'items', 'stops', 'ideas', 'details', 'missions', 'sentences', 'cards', 'words']:
        arr = block.get(key, [])
        if not arr:
            continue
        sample = arr[0]
        ans_keys = [k for k in sample.keys() if 'answer' in k.lower() or 'correct' in k.lower()]
        short = {k: sample[k] for k in list(sample.keys())[:5]}
        print(f'  {key}[0] ans_keys={ans_keys} sample={short}')
