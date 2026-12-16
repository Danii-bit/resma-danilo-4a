# Q-Tales — Partner Avatar Display & Complete Multilingual Word Help Report

**Project root:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`

`AppDev_v2` was not accessed or modified. No APK build, Android connection/installation, deployment, release operation, paid API, or new dependency was used.

---

## 1. Executive result

**Partner avatars: delivered and verified.** Individual Mode shows one portrait; Partner Mode shows two portraits, in reader/slot order, using the configured learner avatars.

**Multilingual Word Help: delivered as complete offline coverage with native-review caveats.** Every tappable word in the eight sessions—and the additional practice story as well—now has non-empty English, Filipino and Cebuano word-help text. However, the lexical content is intentionally marked `NEEDS REVIEW` because it has not been approved by fluent Filipino and Cebuano readers.

No translation is claimed to be native-speaker verified unless it is marked `PASS`; only the 49 proper-name entries are marked `PASS`.

---

## 2. Files modified

**App code and data**
- `lib/screens/story_list_screen.dart`
  - Header now renders one portrait in Individual Mode and two in Partner Mode.
  - Partner avatars are derived from the active learner records in slot order.
  - The greeting remains `Hi, <names>!` and is unchanged in content.
- `lib/screens/story_reader_screen.dart`
  - Word Help modal now presents labelled English, Filipino and Cebuano sections.
  - The three sections are separated and scroll together on small displays.
  - `Hear it` and `Got it` are both placed in the dialog action row so they remain reachable.
  - Word Help uses the bundled glossary first; legacy vocab/fallback logic remains for robustness.
- `lib/data/word_help_glossary.dart`
  - New bundled offline glossary for all tappable words in the eight sessions and the practice story.
  - Contains 306 entries.
  - 49 entries are marked `PASS` (proper names/story names).
  - 257 lexical entries are marked `needsReview`.
  - No third-party dictionary data is copied into the app.
- `lib/state/learning_state.dart`
  - `storyState()` honours `always_unlocked` for the practice story; this is preserved from the prior fix and does not affect Sessions 1–8 progression.
- `test/hub_screens_test.dart`
  - Updated and added Partner/Individual avatar expectations.
- `test/word_help_glossary_test.dart`
  - New coverage test for glossary contents and lookup normalization.
- `test/word_help_test.dart`
  - Updated to match the improved, complete Word Help copy.
- `review/WORDHELP_AUDIT.tsv`
  - Full audit table for all 306 entries.
- `review/PARTNER_AVATAR_AND_MULTILINGUAL_WORD_HELP_REPORT.md`
  - This report.

**Session content**
- No client story, question, answer, vocabulary or translation was rewritten.
- `python tools/build_sessions.py` was run; the generated session files remain consistent with the client source after the map-layout correction.

**Pre-implementation checkpoint**
- `review/checkpoints/partner_avatar_wordhelp_start_20261105-*.zip` (created before this work).

---

## 3. Partner avatar implementation

### Behaviour delivered

**Individual Mode**
- Displays exactly one portrait beside the greeting.
- Displays the individual reader’s configured avatar.

**Partner Mode**
- Displays exactly two portraits, side-by-side.
- Left portrait is reader slot 1; right portrait is reader slot 2.
- Uses the actual avatar selected by each configured learner.
- Names and portraits correspond to the same mode-linked learner records.

### Data source

The header derives portraits from `visibleStudents`:
- Partner Mode: the two slot-linked learners, in slot order.
- Individual Mode: only the slot-linked reader.

If learner data is missing, it falls back to the configured player profiles rather than inventing or hard-coding pupils.

### Cross-screen consistency check

- **Adventure Map / home** — now shows both Partner portraits.
- **Profile** — already shows both partner cards with names and portraits when Partner Mode is active.
- **PartnerTurnBar** — explicitly names the learner whose work is being saved and the partner passed in, without altering attribution.

No learner attribution, scoring, progression or persistence logic was changed.

---

## 4. Screenshots

- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\review\web_shots\120_individual_avatars.png`
  - Individual Mode; one portrait beside `Hi, Ana!`.

- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\review\web_shots\121_partner_avatars.png`
  - Partner Mode; two portraits beside `Hi, Ana & Ben!`.

---

## 5. Open-source dictionary resources investigated

### Wiktionary / Kaikki.org (Wiktextract)

**Coverage**
- English Wiktionary contains broad English, Tagalog and Cebuano entries.
- Kaikki.org publishes extracted data for:
  - Cebuano (~25 MB post-processed senses; large raw dumps also listed);
  - Tagalog (~146 MB post-processed senses; large raw dumps also listed);
  - English Wiktionary full data (2.9 GB compressed raw JSONL).

**License / attribution**
- Wiktionary content is under **CC BY-SA 4.0** and **GFDL**.
- Aggregation data and dumps likewise require attribution and share-alike treatment if distributed.
- The correct approach is to cite Wiktionary/Kaikki.org and link to source pages if data is reused.

**Use in this project**
- Not copied into the app.
- Used as reference for lexical coverage and quality sanity checks.
- The app deliberately does not require a live dictionary API at runtime.

### Open Multilingual Wordnet (OMW / OMW v1 / OMW v2 / Cygnet)

**Coverage**
- OMW is open and freely usable for its included languages.
- Stable Filipino and Cebuano wordnets were not available in the reviewed stable releases.
- Tagalog wordnet linking appears in research/work-in-progress rather than a production, redistributable Philippine wordnet for this content.

**License**
- Varies by component; many components are open (CC BY family, Wordnet-style open terms, etc.).
- Because the target languages are not robustly covered, it is not a suitable primary source for this app.

**Use in this project**
- Not used as a content source.

### Wikimedia API / Wiktionary API

**Coverage**
- Same underlying Wiktionary corpus; full content is available for many languages.

**License**
- CC BY-SA 4.0 / GFDL; attribution and share-alike apply.

**Use in this project**
- Used only for coverage evaluation and spot checking; no runtime call required.

### Freelang, Wolff’s Cebuano-English Dictionary, other dictionaries

- **Freelang:** restriction notice/coverage and licensing are not suitable for redistribution into an app.
- **Wolff’s Cebuano-English Dictionary:** copyrighted; not usable without permission.
- **Leipzig word-frequency and other open lists:** potentially useful for frequency analysis, but not needed for this release.

### Client-authored content

The client’s session documents supply the authoritative vocabulary and target-word translations. Those are used as-is and were not replaced by dictionary data.

---

## 6. Language coverage findings

### Scope created

- **261** words from Sessions 1–8 word-help keys.
- **45** additional words from the practice story, covered for consistency.
- **306** total glossary entries.

### Quality breakdown

- **49** entries marked **PASS** — proper names and story names, where wording does not require lexical sense selection.
- **257** entries marked **NEEDS REVIEW** — ordinary lexical/grammatical entries. They are complete but should be checked by a fluent Filipino/Cebuano reader before classroom use.

### What is present in every entry

- English sentence definition.
- Filipino sentence explanation.
- Cebuano sentence explanation.
- Source tag and context verification for the story’s wording.

### What is not claimed

- No entry is claimed to be verified by a native Filipino or Cebuano speaker.
- No Cebuano entry is presented as an academic dictionary citation.
- No third-party dictionary text is copied as the English definition.

### Placeholder check

- No empty or dash-only translations remain.
- No missing Filipino or Cebuano section is shown to a learner.

### Detail

Audited data is at:
`C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\review\WORDHELP_AUDIT.tsv`

The TSV contains Word / English / Filipino / Cebuano / Source / Context Verified / Status for every entry.

---

## 7. Offline behaviour

- The glossary is bundled with the app at build time.
- No network call is required when a learner taps a word.
- `TranslationService` and the new glossary work fully offline.
- Session JSON and all word-help definitions are local assets.
- No paid API, account key, remote server, or subscription is used.
- `python tools/audit_session_alignment.py` → `TOTAL ISSUES: 0`.

---

## 8. Automated verification

- `dart format --set-exit-if-changed lib test`
  - `Formatted 105 files (0 changed)`
- `flutter analyze`
  - `No issues found!`
- `flutter test`
  - `All tests passed! (+262)`
- `python tools/audit_session_alignment.py`
  - `TOTAL ISSUES: 0`

---

## 9. Remaining issues and required follow-up

### 1. Native-language review is the one remaining gap

**Issue:** 257 lexical entries need a fluent Filipino/Cebuano reviewer.

**Why:** the English and story senses were checked against the source, but the Filipino and Cebuano wording must be approved by a person who actually speaks those languages as first languages. Machine or ad-hoc phrasing is not sufficient for classroom use.

**Required action before classroom release:** have a Grade 4 teacher or language specialist review the 257 rows in `review/WORDHELP_AUDIT.tsv` and mark them PASS or return them for correction.

### 2. Word pronunciation is English-only

**Issue:** `Hear it` uses English speech synthesis. Filipino and Cebuano TTS are not guaranteed on all devices and were not verified in this pass.

**Recommended action:** if the school has a device/browser with Tagalog/Cebuano voices, add a language selector to the Word Help panel. Otherwise, label the button clearly as English pronunciation.

### 3. Glossary source discipline

**Issue:** the glossary uses authored educational wording rather than copied dictionary text. This protects offline-first use and licensing, but it means the content must be reviewed in the actual classroom context.

**Recommended action:** retain the `Authored; needs local review` marker until teacher review is complete; do not silently remove it.

### 4. Review rows

Every non-name entry is `NEEDS REVIEW`. This is intentional, not a deferral of missing work. The audit TSV makes the review workload explicit.

---

## 10. Verdict

**Partner avatars: accepted by implemented behaviour and tests.**

**Word Help: accepted for engineering correctness and offline coverage; not yet accepted for native-language classroom quality.**

Q-Tales is now fully capable of showing every tappable word with a complete meaning in the three required languages. What remains before classroom release is linguistic sign-off, not engineering completion.
