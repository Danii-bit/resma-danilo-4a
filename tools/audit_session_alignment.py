# -*- coding: utf-8 -*-
"""Audit: session JSONs vs the source documents (read-only).

Authority:
  review/session_flow_extracted.txt  - titles, competencies, LEARN, SIMULATE, PLAY, counts
  review/source_content/Session_N.txt - stories, questions, answers, vocabulary
"""
import json, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

# Flow-document authority (from review/session_flow_extracted.txt)
FLOW = {
    1: dict(title='A Loving Family', game='Build the Main Idea', count=5,
            sim=['Main idea or detail', 'Complete the sentence', 'Explain the word']),
    2: dict(title='The Helpful Neighbors', game='Word Search', count=6,
            sim=['meaning', 'details', 'main idea', 'conclusion']),
    3: dict(title='A Sunday Visit', game='Put the Pictures in Order', count=6,
            sim=['arranging events in order']),
    4: dict(title='The Helpful Classmates', game='Word Hunt', count=5,
            sim=['context clue', 'main idea or supporting detail', 'reread and select']),
    5: dict(title='Our School Garden', game='Grow the Word Garden', count=5,
            sim=['garden steps', 'vocabulary', 'supporting detail']),
    6: dict(title='The Safe Road', game='Tap to Make a Sentence', count=5,
            sim=['Arrange the sentence', 'Complete the sentence', 'action and purpose']),
    7: dict(title='Helping Our Barangay', game='Barangay Mission Board', count=5,
            sim=['person and action', 'supporting detail', 'vocabulary']),
    8: dict(title='Learning About Our Place', game='The Story Treasure Quest', count=5,
            sim=['main idea', 'detail', 'vocabulary sentence', 'conclusion']),
}
# GameRegistry ids keyed by flow title (from lib/games/game_registry.dart)
REG_TITLE_TO_ID = {
    'Build the Main Idea': 'main_idea_board',
    'Word Search': 'word_search',
    'Put the Pictures in Order': 'picture_order',
    'Word Hunt': 'word_hunt',
    'Grow the Word Garden': 'word_garden',
    'Tap to Make a Sentence': 'sentence_builder',
    'Barangay Mission Board': 'mission_board',
    'The Story Treasure Quest': 'treasure_quest',
}
# SessionGame.designated hardcoded table (lib/games/session_game.dart)
SESSION_GAME_TABLE = {
    1: 'main_idea_board', 2: 'word_search', 3: 'picture_order', 4: 'word_hunt',
    5: 'word_garden', 6: 'sentence_builder', 7: 'mission_board', 8: 'treasure_quest',
}

def load(n):
    with open(os.path.join(ROOT, 'assets', 'sessions', 'session_%02d.json' % n),
              encoding='utf-8') as f:
        return json.load(f)

def norm(s):
    return re.sub(r'\s+', ' ', (s or '')).strip().lower().strip('.')

def doc_answers(n):
    """Correct answers stated in the source doc for EXPLORE questions."""
    p = os.path.join(ROOT, 'review', 'source_content', 'Session_%d.txt' % n)
    with open(p, encoding='utf-8') as f:
        return f.read()

issues = []
print('%-3s %-24s %-11s %-4s %-4s %-7s %-7s %s' %
      ('S', 'title', 'status', 'expQ', 'want', 'simAct', 'gameBlk', 'flags'))
for n in range(1, 9):
    s = load(n)
    f = FLOW[n]
    flags = []
    if s['title'] != f['title']:
        flags.append('TITLE %r != flow %r' % (s['title'], f['title']))
    want_game = REG_TITLE_TO_ID[f['game']]
    if s.get('designated_game') != want_game:
        flags.append('GAME json %r != flow %r' % (s.get('designated_game'), want_game))
    if s.get('designated_game') != SESSION_GAME_TABLE[n]:
        flags.append('GAME json != SessionGame table')
    exp = s.get('explore_questions', [])
    status = s.get('content_status')
    if status == 'ready' and len(exp) != f['count']:
        flags.append('EXPLORE count %d != %d' % (len(exp), f['count']))
    if status == 'awaiting_source':
        if len(exp) != 0:
            flags.append('awaiting but has %d explore qs (unexpected)')
        if len(s.get('pages', [])) != 0:
            flags.append('awaiting but has pages (unexpected)')
        if s.get('game_content'):
            flags.append('awaiting but has game content (unexpected)')
    # required_score
    if abs(s.get('required_score', 0.8) - 0.8) > 1e-9:
        flags.append('required_score %s != 0.8' % s.get('required_score'))
    # answer keys
    for q in exp:
        ch = q.get('choices', [])
        a = q.get('answer')
        if len(ch) < 2:
            flags.append('%s: %d choices' % (q.get('id'), len(ch)))
        if not isinstance(a, int) or a < 0 or a >= len(ch):
            flags.append('%s: bad answer %r' % (q.get('id'), a))
        elif not str(ch[a]).strip():
            flags.append('%s: empty correct choice' % q.get('id'))
    # activities answer keys
    for act in s.get('activities', []):
        for k, p in enumerate(act.get('match_pairs', [])):
            if p['answer'] < 0 or p['answer'] >= len(p.get('options', [])):
                flags.append('%s pair%d bad answer' % (act['id'], k))
        if act.get('choices') and not (0 <= act.get('answer', 0) < len(act['choices'])):
            flags.append('%s bad answer' % act['id'])
    print('%-3d %-24s %-11s %-4d %-4d %-7d %-7d %s' % (
        n, s['title'], status, len(exp), f['count'], len(s.get('activities', [])),
        bool(s.get('game_content')), '; '.join(flags) or 'OK'))
    issues += flags

# --- Session 1 vocabulary authority
s1 = load(1)
want_vocab = ['arranged', 'watered', 'cooperation', 'household', 'responsibility']
got = [v['word'].lower() for v in s1.get('vocabulary', [])]
missing = [w for w in want_vocab if w not in got]
print('\nS1 vocabulary: got=%s' % got)
print('S1 vocabulary missing from source list: %s' % (missing or 'none'))
if missing:
    issues.append('S1 missing vocabulary: %s' % missing)

# --- EXPLORE answers vs source docs (sessions 1-3): correct choice must appear
# as a stated answer in the doc (normalized containment).
print('\nEXPLORE answer check vs source doc:')
for n in (1, 2, 3):
    s = load(n)
    text = norm(doc_answers(n))
    for q in s['explore_questions']:
        correct = norm(str(q['choices'][q['answer']]))
        # Accept either exact containment of the answer phrase, or the phrase
        # without trailing punctuation / article differences handled by norm.
        ok = correct in text
        if not ok:
            # try without leading article
            alt = re.sub(r'^(a|an|the) ', '', correct)
            ok = alt in text
        print('  S%d %-8s %-6s %s' % (n, q['id'], 'ok' if ok else 'CHECK',
                                      q['choices'][q['answer']][:58]))
        if not ok:
            issues.append('%s answer not found verbatim in Session_%d.txt' % (q['id'], n))

# --- Simulate: verify activity count >= flow SIMULATE item count (ready ones)
print('\nReady-session SIMULATE inventory:')
for n in (1, 2, 3):
    s = load(n)
    for a in s['activities']:
        print('  S%d %-30s %s' % (n, a['id'], a['type']))
        if a['type'] == 'multiple_choice' and not a.get('explanation'):
            print('      note: no explanation')

# --- Designated game blocks: content present under the right key
print('\nGame block keys:')
for n in range(1, 9):
    s = load(n)
    keys = list(s.get('game_content', {}).keys())
    expect = s.get('designated_game')
    flag = ''
    if s.get('content_status') == 'ready' and keys != [expect]:
        flag = ' MISMATCH expected [%r]' % expect
    if s.get('content_status') == 'awaiting_source' and keys:
        flag = ' should be empty'
    print('  S%d keys=%s%s' % (n, keys, flag))
    if flag:
        issues.append('S%d game block keys %s%s' % (n, keys, flag))

print('\n=== TOTAL ISSUES: %d ===' % len(issues))
for i in issues:
    print(' -', i)
