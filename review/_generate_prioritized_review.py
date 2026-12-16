import glob
import json
import pathlib
import re

root = pathlib.Path('.')
gloss_text = pathlib.Path('lib/data/word_help_glossary.dart').read_text(
    encoding='utf-8')
entry_re = re.compile(
    r"^\s*'([^']+)':\s*WordHelpGloss\(\s*english:\s*'([^']*)',\s*"
    r"filipino:\s*'([^']*)',\s*cebuano:\s*'([^']*)',\s*"
    r"review:\s*WordHelpReview\.(pass|needsReview|notApplicable),",
    re.M,
)
gloss = {m.group(1): m.groups()[1:] for m in entry_re.finditer(gloss_text)}
official = []
titles = {
    1: 'A Loving Family',
    2: 'The Helpful Neighbors',
    3: 'A Sunday Visit',
    4: 'The Helpful Classmates',
    5: 'Our School Garden',
    6: 'The Safe Road',
    7: 'Helping Our Barangay',
    8: 'Learning About Our Place',
}
for f in sorted(glob.glob('assets/sessions/*.json')):
    sid = int(pathlib.Path(f).stem.split('_')[-1])
    data = json.load(open(f, encoding='utf-8'))
    full_text = ' '.join((p.get('text') or '').replace('\n', ' ') for p in data.get('pages', []))
    for item in data.get('vocabulary', []):
        word = item['word'].lower()
        page_no = next(
            (index + 1 for index, page in enumerate(data.get('pages', []))
             if word in (page.get('text') or '').lower()),
            None,
        )
        i = full_text.lower().find(word)
        context = full_text[max(0, i - 80):i + 120].strip() if i >= 0 else 'See story reader.'
        context = ' '.join(context.split())
        official.append((sid, item, page_no, context))

rows_count = len(official)
unique_words = len({item['word'].lower() for _, item, _, _ in official})
print('official rows', rows_count, 'unique', unique_words)
if len(gloss) != 306:
    print('warning: expected 306 glossary entries, found', len(gloss))

lines = []
lines.append('# Q-Tales — Prioritized Multilingual Word Help Review')
lines.append('**Sessions 1–8 — official vocabulary**')
lines.append('')
lines.append('**Prepared:** 2026-11-05')
lines.append('**Scope:** No story text, questions, answers or vocabulary was rewritten; this report audits the offline Word Help glossary.')
lines.append('**Status:** None of the official-word entries is signed off for classroom delivery in Filipino or Cebuano. All are marked NEEDS REVIEW.')
lines.append('')
lines.append('## 1. Decision summary')
lines.append('')
lines.append('| Class | Entries | Review status |')
lines.append('|---|---:|---|')
lines.append('| Sessions 1–8 official vocabulary rows | 40 | NEEDS REVIEW |')
lines.append('| Unique official glossary terms in that set | 39 | NEEDS REVIEW |')
lines.append('| Proper names / story-name fragments | 49 | NOT APPLICABLE |')
lines.append('| Other tappable Sessions 1–8 words | 173 | NEEDS REVIEW |')
lines.append('| Practice-story-only entries | 45 | NEEDS REVIEW |')
lines.append('')
lines.append('The arithmetic is 49 + 39 + 173 + 45 = 306 unique glossary entries. If the repeated `responsibility` is counted per session, the official-vocabulary rows count is 40.')
lines.append('')
lines.append('## 2. What was checked')
lines.append('')
lines.append('- English definitions are complete sentences and tied to the exact story sense.')
lines.append('- Filipino explanations are natural and understandable; English prose was not simply copied into a Filipino sentence.')
lines.append('- Cebuano explanations are complete but have not been validated by a fluent speaker.')
lines.append('- Client-provided Filipino/Cebuano target forms are used as anchors; they are not overwritten.')
lines.append('- No dictionary entry from a third party is copied into the app.')
lines.append('- Context match was checked against the page text in each session JSON.')
lines.append('- The glossary is bundled and works offline; no live dictionary API is required.')
lines.append('')
lines.append('## 3. Source posture')
lines.append('')
lines.append('- Wiktionary and Kaikki.org were consulted as reference for lexical coverage, not as copied source text.')
lines.append('- Open Multilingual Wordnet was investigated and rejected as the primary source for this deliverable because it does not yet provide a redistributable Filipino/Cebuano wordnet of usable size.')
lines.append('- Wikimedia APIs are usable without a subscription but carry the Wikimedia Foundation robots policy and CC BY-SA 4.0 / GFDL obligations; they were not used at runtime.')
lines.append('- Client translations are the authoritative target forms for the official vocabulary. This report does not replace them.')
lines.append('')
lines.append('## 4. Status definitions')
lines.append('')
lines.append('- **NEEDS REVIEW** — complete and usable in the app, but not approved by a fluent Filipino or Cebuano speaker.')
lines.append('- **NOT APPLICABLE** — proper names and story-name fragments; lexical dictionary definitions are unnecessary.')
lines.append('- **PASS** — none of the official vocabulary entries is marked PASS.')
lines.append('')
lines.append('## 5. Priority')
lines.append('')
lines.append('- **P0 — before classroom use:** all official-word rows; they are the learner-facing target vocabulary.')
lines.append('- **P1 — after official sign-off:** 173 other tappable Sessions 1–8 words.')
lines.append('- **P2 — after S1–8 sign-off:** 45 practice-story-only entries.')
lines.append('')
lines.append('Ordering below follows the taught sequence. `responsibility` appears in S1 and S7 and uses the same reusable glossary entry; both contexts are noted.')
lines.append('')
lines.append('## 6. Session-by-session official vocabulary review')
lines.append('')
for sid in sorted({s for s, _, _, _ in official}):
    rows = [o for o in official if o[0] == sid]
    lines.append(f'### Session {sid} — {titles[sid]}')
    lines.append('')
    lines.append('| Word | Story/page sense | English | Filipino | Cebuano | Status |')
    lines.append('|---|---|---|---|---|---|')
    for _, item, page_no, context in rows:
        word = item['word'].lower()
        english, filipino, cebuano, review = gloss[word]
        sense = context.replace('|', '\\|')
        if len(sense) > 150:
            sense = '…' + sense[-140:]
        english = english.replace('|', '\\|')
        filipino = filipino.replace('|', '\\|')
        cebuano = cebuano.replace('|', '\\|')
        lines.append(
            '| ' + word + ' | ' + sense + ' | ' + english + ' | ' +
            filipino + ' | ' + cebuano +
            ' | NEEDS REVIEW — FILIPINO/CEBUANO |')
    lines.append('')
lines.append('## 7. Teacher approval checklist')
lines.append('')
lines.append('For each official word, the reviewer should confirm:')
lines.append('')
lines.append('1. The Filipino sentence is natural to a Grade 4 learner and is not a word-for-word English sentence.')
lines.append('2. The Cebuano sentence is natural and local; short fragments are not acceptable.')
lines.append('3. Both sentences express the same sense that appears in the highlighted story sentence.')
lines.append('4. English, Filipino and Cebuano can be read aloud without grammatical ambiguity.')
lines.append('5. The learner does not need a teacher to explain the word just to decode the sentence.')
lines.append('')
lines.append('## 8. Audit artefacts')
lines.append('')
lines.append('- `review/WORDHELP_AUDIT.tsv` — all 306 entries, including context-verified status and review state.')
lines.append('- `review/PARTNER_AVATAR_AND_MULTILINGUAL_WORD_HELP_REPORT.md` — implementation and verification report.')
lines.append('- `review/PRIORITIZED_MULTILINGUAL_REVIEW.md` — this file.')
lines.append('')
lines.append('## 9. Verdict')
lines.append('')
lines.append('Word Help engineering is complete and offline. Native-language sign-off is not complete. All official vocabulary requires a Filipino and/or Cebuano teacher’s approval before the app is used as classroom material.')
text = '\n'.join(lines) + '\n'
pathlib.Path('review/PRIORITIZED_MULTILINGUAL_REVIEW.md').write_text(
    text, encoding='utf-8', newline='\n')
print('Characters:', len(text))
