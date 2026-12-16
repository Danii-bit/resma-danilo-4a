
import csv, pathlib, re
gloss = pathlib.Path('lib/data/word_help_glossary.dart').read_text(encoding='utf-8')
pattern = re.compile(r"'([^']+)':\s*WordHelpGloss\(\s*english:\s*'([^']*)',\s*filipino:\s*'([^']*)',\s*cebuano:\s*'([^']*)',\s*review:\s*WordHelpReview\.(pass|needsReview|notApplicable),", re.M)
entries = list(pattern.finditer(gloss))

counts = {'VERIFIED': 0, 'NEEDS_REVIEW': 0, 'NOT_APPLICABLE': 0}
csv_rows = []

for m in entries:
    word, en, fil, ceb, status = m.groups()
    mapped_status = {'pass': 'VERIFIED', 'needsReview': 'NEEDS_REVIEW', 'notApplicable': 'NOT_APPLICABLE'}[status]
    counts[mapped_status] += 1
    csv_rows.append([word, en, fil, ceb, mapped_status, '', ''])

print(f'Counts: {counts}')
print(f'Total: {sum(counts.values())}')

with open('review/VOCABULARY_VALIDATION_EXPORT.csv', 'w', encoding='utf-8', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(['Word', 'English', 'Filipino', 'Cebuano', 'Status', 'Reviewer Approval', 'Notes'])
    writer.writerows(csv_rows)
