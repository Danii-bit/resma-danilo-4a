import json
for n in [1,4,5,6,7]:
    d = json.load(open(f'assets/sessions/session_0{n}.json', encoding='utf-8'))
    for i,a in enumerate(d['activities']):
        if a.get('type')=='match' or a.get('match_pairs'):
            pairs = a.get('match_pairs',[])
            print(f"S{n} idx={i} id={a['id']} pairs={len(pairs)} prompt={a.get('prompt','')[:50]}")
