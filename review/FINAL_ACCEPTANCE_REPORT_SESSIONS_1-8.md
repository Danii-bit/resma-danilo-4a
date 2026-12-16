# Q-Tales — Final Acceptance Report, Sessions 1–8

**Date:** 2026-11-04 (experience-verification update)
**Scope:** `AppDev_v3` only. `AppDev_v2` was not modified.
**Authoritative source:** `C:\Users\Teacher\Downloads\Session-1-8.docx`
**Verbatim extraction:** `review/source_content/Session_1-8_readable.txt`
**Status:** **Conditionally accepted for client content review. Not release-accepted.**

---

## 1. Bottom line

| Measure | Result |
|---|---|
| Sessions delivered from the client document | **8 of 8 — 100%** |
| Designated PLAY games implemented | **8 of 8 — 100%** |
| Individual / Partner Mode | **Implemented, persisted and tested** |
| Authoritative content audit | **0 issues** (`python tools/audit_session_alignment.py`) |
| Automated test suite | **254 / 254 passing** (29 test files) |
| Static analysis | **No issues** (`flutter analyze`) |
| Formatting | **103 files, 0 changed** (`dart format --set-exit-if-changed lib test`) |
| Visual capture run | **26 capture tests, all passing; 117 PNGs** |
| Generator reproducibility | **8 of 8 session JSONs byte-identical across regeneration** |
| APK / device / release verification | **Not performed — authorization not given** |

**Overall completion: 100% of the authorized eight-session scope** (content,
games, mode, journey, persistence and automated verification). **Release
verification: not started (0%)** because no APK build, device install or release
operation was authorized.

The eight-session curriculum is complete in the app: every session has real
story pages, vocabulary with Word Help, explore questions, SIMULATE tasks, the
designated PLAY game, scoring, completion and result flow. All educational text
that the client supplied is preserved. Acceptance remains conditional because
several source inconsistencies and product decisions still need client sign-off,
and because no on-device or release verification was authorized.

---

## 2. What was delivered

Each session follows the same journey:

**LEARN → EXPLORE → SIMULATE → PLAY → RESULT → PROGRESS**

- **LEARN** — lesson explanation and five vocabulary cards (word, English
  meaning, Filipino, Cebuano, example sentence).
- **EXPLORE** — the client's story split into four pages only at sentence
  boundaries; every sentence is preserved exactly. Any word in the story can be
  tapped for Word Help, and the Word Help panel returns to the same page.
- **SIMULATE** — the client's guided practice tasks (match, multiple choice,
  ordering, complete-the-sentence) with hints, retries, explanations and
  per-learner recording.
- **PLAY** — the session's designated game, described in section 5.
- **RESULT** — score, best score, required 80%, rewards, skills practised and
  the next step.
- **PROGRESS** — per-learner totals, skill evidence, word opens, story history
  and the pair comparison where Partner Mode is active.

Progression integrity:

- A story is completed and the next one unlocked at **80%** on the SIMULATE
  work, not by playing games.
- PLAY games are **practice only**; they do not unlock stories.
- Results are recorded against the learner captured when the activity or game
  began; a mid-round switch cannot reassign work already answered.
- Repeated attempts do not farm stars or inflate the recorded best score.
- These rules are covered by `test/assessment_integrity_test.dart`,
  `test/play_mode_test.dart` and `test/learner_progress_test.dart`.

The app remains offline-first: bundled content, bundled fonts and audio, no
internet permission in the release manifest (debug/profile keep Flutter's
development-only permission), no paid or subscription service, and no runtime
content download.

---

## 3. Individual and Partner Mode

Mode is an explicit, persisted setting. The default and every legacy save open
in **Partner Mode**, so existing pair records are unchanged.

| Behaviour | Individual Mode | Partner Mode |
|---|---|---|
| Readers required at setup | Reader 1 only | Reader 1 and Reader 2 |
| Learners linked to sessions | Slot 1 only | Slots 1 and 2 |
| Active learner | Forced to reader 1 | Either partner |
| Turn ribbon | Hidden | “Ana's turn – discuss together” |
| Pass control | Not shown | “Pass to Ben” on the game-finished screen |
| Progress pair tab | Hidden | Visible |
| Learner switch list | One learner | Both learners |
| Switching mode | Hides reader 2, never deletes the record | Restores both linked readers |

Attribution is captured at the start of an activity or game. Answers already
given stay with the learner who gave them; the pass action changes only who is
credited next. `test/play_mode_test.dart` covers defaults, persistence, one/two
reader setup, hidden-reader retention, visible learner lists, pairing, turn-bar
copy and the pass flow (13 tests).

Visual confirmation was captured in both modes:

- `s1_individual_simulate_360.png` — no partner ribbon; one active learner.
- `s1_individual_progress_360.png` — one learner; no “The pair” tab.
- The Partner Mode journey captures show the turn ribbon and “Pass to Ben”.

---

## 4. Per-session status

All eight sessions are `content_ready: true` and `content_status: ready`.

| # | Story title | LEARN title | Pages | Explore Qs | SIMULATE tasks | PLAY game | Max score | Status |
|---|---|---|---:|---:|---:|---|---:|---|
| 1 | A Loving Family | The Main Idea and Key Details | 4 | 5 | 5 | Build the Main Idea (`main_idea_board`) | 5 | Ready |
| 2 | The Helpful Neighbors | Learn About Helpful Neighbors | 4 | 6 | 5 | Word Search (`word_search`) | 10 | Ready |
| 3 | A Sunday Visit | Learn About Story Sequence | 4 | 6 | 5 | Put the Pictures in Order (`picture_order`) | 9 | Ready |
| 4 | The Helpful Classmates | Learn About Context Clues | 4 | 5 | 3 | Word Hunt (`word_hunt`) | 5 | Ready |
| 5 | Our School Garden | Learn About Our School Garden | 4 | 5 | 3 | Grow the Word Garden (`word_garden`) | 5 | Ready |
| 6 | The Safe Road | Learn About Road Safety | 4 | 5 | 5 | Tap to Make a Sentence (`sentence_builder`) | 5 | Ready |
| 7 | Helping Our Barangay | Learn About Helping Our Barangay | 4 | 5 | 3 | Barangay Mission Board (`mission_board`) | 5 | Ready |
| 8 | Learning About Our Place | Learn About Our Place | 4 | 5 | 4 | The Story Treasure Quest (`treasure_quest`) | 5 | Ready |

Total: **32 story pages, 42 explore questions, 33 SIMULATE tasks, 40 vocabulary
cards**. Session JSON total: **109,564 bytes** across eight files.

---

## 5. PLAY game mechanics

Every game gives a hint, allows retries, explains the answer, records the result
through `GameSession`, and calls completion only after the real work is done.
Score is correctness only; speed is never scored.

| Session | Game | Real mechanic | Scored steps | Max |
|---|---|---|---:|---:|
| 1 | Build the Main Idea | Choose the main idea and place it on the board, attach the supporting detail, then answer three story questions. The board keeps what was built so the idea and its evidence sit side by side. | Main idea + detail + 3 questions | 5 |
| 2 | Word Search | Find five words in a 10×10 grid by selecting a contiguous straight horizontal or vertical run, forwards or backwards. Intermediate prefixes are not misses; a found word cannot score twice. The last found word opens the five comprehension questions. | 5 words + 5 questions | 10 |
| 3 | Put the Pictures in Order | Tap an illustrated story card, then the numbered space where it belongs. Check the order and fix any mistake before answering five questions. | 4 placements + 5 questions | 9 |
| 4 | Word Hunt | Word tracks are hidden in the scene. Tapping a track opens its own meaning list; choosing the meaning that fits the story's context catches the word. Tracks are practice and are **not** scored. | 5 context questions | 5 |
| 5 | Grow the Word Garden | Each correct answer grows one plant. A wrong answer grows nothing, gives encouragement, and lets the learner try the same plant again. | 5 garden items | 5 |
| 6 | Tap to Make a Sentence | Word tiles, including extra words that do not belong, are tapped in order to build the target sentence; the learner can check and fix it. Then three questions follow. | 2 sentence builds + 3 questions | 5 |
| 7 | Barangay Mission Board | The real Session 7 content supplies questions, not mission pairings, so the board opens in question mode with the real five story questions. A pairing deck from older content still works when supplied. | 5 questions | 5 |
| 8 | The Story Treasure Quest | A trail of five treasure spots. A correct reading answer opens the chest and advances the trail; a wrong answer keeps the learner at the same spot. | 5 treasure stops | 5 |

Implementation files: `lib/games/main_idea_board_game.dart`,
`word_search_game.dart`, `picture_order_game.dart`, `word_hunt_game.dart`,
`word_garden_game.dart`, `sentence_builder_game.dart`,
`mission_board_game.dart`, `treasure_quest_game.dart`, with shared behaviour in
`game_shell.dart` and `session_game.dart`.

---

## 6. Visual verification performed

The harness in `tool/visual_capture_test.dart` renders the real populated
screens with the app's bundled Baloo 2 and Nunito fonts and saves them under
`review/screenshots/experience/`. It is a review tool, not part of the shipped
app. The final run produced **117 PNGs** from **26 capture tests**.

### 6.1 Games

For each of the eight designated games the following real states were captured
and inspected at **360 px** and **430 px**:

- the populated opening screen (hierarchy, instructions, buttons, illustration,
  progress rail, hint control);
- the hint dialog;
- a wrong-answer feedback state;
- a correct-answer feedback state;
- the genuine completion screen (score and “Play Again”, plus “Pass to Ben” in
  Partner Mode).

| Session | Game | 360 open | 430 open | Hint | Wrong | Correct | Completion | Finding |
|---|---|---|---|---|---|---|---|---|
| 1 | Build the Main Idea | Pass | Pass | Pass | Pass | Pass | Pass | Fits; board and options readable |
| 2 | Word Search | Pass | Pass | Pass | Pass | Pass | Pass | Fits after grid-margin fix; 10×10 grid fully visible at 430 and usable at 360 |
| 3 | Picture Order | Pass | Pass | Pass | Pass | Pass | Pass | Four slots and both actions fit |
| 4 | Word Hunt | Pass | Pass | Pass | Pass | Pass | Pass | Word tracks and meaning list readable |
| 5 | Word Garden | Pass | Pass | Pass | Pass | Pass | Pass | Garden grows only on correct answers; completion clear |
| 6 | Sentence Builder | Pass | Pass | Pass | Pass | Pass | Pass | Tiles wrap; check/undo actions fit |
| 7 | Mission Board | Pass | Pass | Pass | Pass | Pass | Pass | Question-mode subtitle now matches the real content |
| 8 | Treasure Quest | Pass | Pass | Pass | Pass | Pass | Pass | Trail and answers fit; completion clear |

No remaining overflow, clipping or unreachable control was found in the eight
game screens at the inspected widths.

### 6.2 Learning journey

- LEARN intro captured for all eight sessions at 360 px and 430 px.
- Reader first page captured for all eight sessions, plus Word Help opened,
  dismissed and returned to the same page.
- SIMULATE first activity captured for all eight sessions at 360 px and 430 px.
- Session 2 was driven end-to-end through the real content:
  - LEARN → reader → Word Help open/return;
  - all four pages → Story Check (six questions) with correct feedback;
  - five official SIMULATE activities with correct feedback;
  - the Word Search PLAY game (five words + five questions) to completion;
  - “See My Story Result” → RESULT: **100%, 5 of 5, required 80%, Story
    Complete!, next location unlocked**;
  - “View Progress” → PROGRESS: learner Ana, 100% accuracy, completed story
    and skill evidence.

The session-2 journey test asserts that session 3 is unlocked and the recorded
best score is at least 80% before the result screen is read.

### 6.3 Defects found and fixed during this verification

1. **Word Search horizontal overflow — 24 px.** The 10×10 letter tiles each
   carried a 1.2 px per-side margin that the cell-size calculation ignored, so
   the grid was always `2.4 × grid.size` wider than its constraint. The cell size
   now subtracts those margins. A regression test renders all eight games at
   360 px.
2. **Progress skill-row overflow — 2 px.** A skill's “correct” evidence, recent
   accuracy and trend badge were forced onto one row. The evidence now wraps.
3. **Progress label/value collision.** “Questions answered” touched its value at
   360 px. A gap was added; the label now wraps to two lines rather than
   truncating or colliding.
4. **Mission Board subtitle mismatch.** The registry subtitle described pairing
   while the real Session 7 content opens in question mode. `GameShell` now
   accepts a subtitle override, and the Mission Board supplies the question-mode
   subtitle.
5. **Flaky randomization test (test-only).** At the default 800×600 test surface,
   a shuffled option could sit under the fixed hint bar, so the tap missed. The
   test now uses a taller surface. This was a test-harness reliability issue, not
   an app defect.

### 6.4 Remaining visual limitations

- **Session 8 LEARN has no separate “old photographs” artwork.** The source
  describes old photographs on that screen; the app uses its code-drawn
  community/landmark illustration and the lesson text. Recorded, not hidden.
- **Headless captures show boxes for emoji game icons.** The capture harness has
  no emoji font loaded, so the registry's emoji icon glyphs paint as tofu. This
  is a capture limitation, not an app defect; Material icons and text render
  correctly. Physical-device rendering still needs the authorized device pass.
- **Progress label wraps at 360 px.** “Questions answered” uses two lines at the
  narrowest width to keep both label and value complete. This is an accepted
  narrow-screen compromise, not clipping.
- No other overflow or clipping was found in the inspected game, journey, result
  or progress screens.

---

## 7. Content fidelity and client decisions

### 7.1 Verification performed

- All eight sessions were generated by the single canonical builder,
  `tools/build_sessions.py`; two consecutive regenerations produced
  **byte-identical** JSON for all eight files.
- Every story paragraph is an exact normalized substring of
  `review/source_content/Session_1-8_readable.txt` (only curly quotes, dashes
  and whitespace are normalized).
- Every story token has a `word_help` entry.
- Vocabulary counts, meanings, Filipino and Cebuano translations, explore
  questions, SIMULATE tasks, answer indexes and game shapes were checked against
  the source.
- `python tools/audit_session_alignment.py` reports **TOTAL ISSUES: 0**.

### 7.2 Client-source observations — preserved, not “fixed”

1. **Session 1 screen title vs story title.**
   The source screen layout calls the session title **“Home Sweet Home in
   Quezon”**, while the story itself is titled **“A Loving Family”**. The app
   uses **“A Loving Family”** as the story/session title. The LEARN heading
   **“The Main Idea and Key Details”** is app-written because the source gives
   the lesson content but no explicit LEARN screen title.
2. **Session 8 question 1 answer vs story wording.**
   The source question answer says **“They visited a community display with old
   photographs.”** The story says **“Ivan, Thristan, and Frank saw old
   photographs in town.”** Both wordings are preserved exactly in their own
   places; the app does not rewrite either one.
3. **Session 2 name.**
   The source uses **“Andrei”** in the story and questions, and the app uses
   exactly that form. No longer variant appears in the delivered content.
4. The alleged Session 1 Q2 **“D. Correct answer: A.”** issue does not exist in
   the client `.docx` and is not treated as a defect.

### 7.3 App-written material that needs client review

The client's names, stories, vocabulary, translations, questions and intended
answers are preserved. Where the source supplies answer choices, those choices
are preserved; where it supplies only the answer, the app writes the distractors
and flags this for review. The app also necessarily writes:

- hints, explanations and encouragement copy where the source does not supply
  them;
- distractors for questions where the source supplies only the answer (for
  example, several Session 8 questions);
- game framing, button labels, transition messages and result copy;
- the LEARN heading for Session 1, as noted above.

These are flagged for client sign-off rather than presented as client text.

### 7.4 Session 8 history note

The source itself says: **“The story is a fictional learning narrative. Any
factual claims about Quezon's history must be checked against reliable local
historical sources before being added.”** The app adds **no** external
historical claims. The lesson remains main idea, key details, vocabulary and
community discussion.

---

## 8. Packages, assets and licences

### 8.1 Toolchain and packages

- Flutter **3.41.8** stable / Dart **3.11.5**.
- `cupertino_icons` 1.0.9
- `path_provider` 2.1.6, with `path_provider_android` 2.2.17 override
- `shared_preferences` 2.5.6
- `audioplayers` 6.7.1
- `flutter_tts` 4.2.5
- `flutter_lints` 6.0.0 (development only)

All are published pub.dev packages. There are no paid, subscription or
advertising services, and no runtime network dependency.

**No new app dependency or bundled asset was added in this round.** The visual
capture harness loads the fonts already bundled with the app and the Material
Icons font from the local Flutter SDK at test time only; neither is added to the
shipped bundle.

### 8.2 Bundled assets

| Asset group | Files | Size | Licence / origin |
|---|---:|---:|---|
| Session JSON | 8 | 109,564 B | Transcribed from the client's `Session-1-8.docx` |
| Practice story + archive | 1 bundled + 7 repository-only | 29,509 B + 7,552 B | Prototype content from the AppDev_v2 reference; only the slot-9 practice story is bundled, the seven archive files are not. Client decision whether the practice story ships |
| Audio | 5 WAV | 794,018 B | Original work synthesised by this project (`tools/make_music.py`, `tools/make_sfx.py`) |
| Fonts | 2 TTF + 2 licence texts | 968,901 B | Baloo 2 and Nunito, **SIL Open Font License 1.1**; both licence files bundled and registered in Settings → Licences |
| Illustrations and art | 0 B of bitmap assets | — | Original code-drawn canvas artwork in `lib/ui/`; no third-party art |
| Launcher icons | generated PNGs | — | Original, drawn by `tools/make_launcher_icons.py` |

No third-party artwork is bundled. The project adds two OFL fonts as its own
third-party assets; Flutter's framework icon font and the standard
`cupertino_icons` package font ship as part of the Flutter toolchain. The merged
**release** manifest declares **no internet permission**; the debug and profile
manifests keep Flutter's development-only INTERNET permission.

---

## 9. Files changed in this round

### Mode and journey

- `lib/state/learning_state.dart` — `PlayMode`, mode-aware setup/linking,
  `visibleStudents`, `partnerOf`, persisted mode, learner attribution.
- `lib/screens/pair_setup_screen.dart`, `avatar_screen.dart`,
  `welcome_screen.dart`, `profile_screen.dart`, `progress_screen.dart` —
  mode-aware setup, reader display, learner chips, pair-tab hiding and progress.
- `lib/ui/learner_switch.dart`, `lib/ui/partner_turn_bar.dart` — visible learner
  switching and partner turn-taking ribbon.
- `lib/screens/activity_host_screen.dart`, `lib/screens/game_screen.dart` —
  captured learner, partner ribbon and game-finished “Pass to …” flow.

### Game and layout fixes

- `lib/games/word_search_game.dart` — grid cell size now leaves room for tile
  margins (fixes 24 px overflow).
- `lib/games/game_shell.dart` — optional subtitle override.
- `lib/games/mission_board_game.dart` — question-mode subtitle.
- `lib/screens/progress_screen.dart` — wrapping skill evidence and label/value
  spacing at narrow widths.

### Tests and review tooling

- `test/play_mode_test.dart` — 13 mode, attribution and UI tests.
- `test/game_screens_test.dart` — 360 px no-overflow sweep across all eight
  games.
- `test/progress_screen_test.dart` — 360 px skill-evidence regression.
- `test/randomization_test.dart` — taller surface for the shuffled-activity test
  (removes a pre-existing tap flake).
- `tool/visual_capture_test.dart` — real-content capture harness for games,
  hints, feedback, completion, all eight LEARN/reader/SIMULATE screens, the full
  session-2 journey and Individual Mode.
- `review/screenshots/experience/*.png` — 117 visual-review captures.

### Content and documentation

- `assets/sessions/session_01.json` … `session_08.json` — regenerated by the
  canonical builder and confirmed byte-identical.
- This report.

No Git repository exists in this workspace, so the filesystem and the files
above are the source of truth for the change list.

---

## 10. Verification results

Commands were run from
`C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`:

| Check | Command | Result |
|---|---|---|
| Formatting | `dart format --set-exit-if-changed lib test` | 103 files, **0 changed** (exit 0) |
| Static analysis | `flutter analyze` | **No issues found** |
| Full test suite | `flutter test` | **254 / 254 passed** in ~57 s |
| Content audit | `python tools/audit_session_alignment.py` | **TOTAL ISSUES: 0** |
| Regeneration | `python tools/build_sessions.py` (twice) | All eight JSONs **byte-identical** |
| Visual capture | `flutter test tool/visual_capture_test.dart` | **26 / 26 passed**, 117 PNGs |

The full test log is saved at `review/_full_test.log`, ending with
`00:57 +254: All tests passed!`. The visual log is at
`review/_visual_capture.log`, ending with `00:59 +26: All tests passed!`.

**Not run:** APK build, device install, on-device manual QA, release signing and
store packaging. These require explicit authorization and, for release, a
keystore that is not in the repository.

---

## 11. Remaining defects and open decisions

### Verified limitations (not hidden)

1. **No on-device verification.** Touch targets, real font/emoji rendering,
   audio, TTS voice availability, performance and small-screen layout have only
   been exercised in widget tests and headless captures, not on a physical
   Android device.
2. **No release build or signing.** The debug APK from an earlier round is not a
   release baseline, and no release keystore exists.
3. **Session 8 LEARN has no separate old-photographs artwork** (see 6.4).
4. **Four Cebuano entries are flagged `needsReview`** in
   `lib/data/cebuano_vocabulary.dart` (`friendly`, `something`, `tried`,
   `would`). The client-supplied S4–S8 translations are present and resolve, but
   these four older entries still need a native speaker's check.
5. **TTS depends on device voices.** If a device has no offline voice installed,
   pronunciation support may be unavailable; the app must be checked on the
   target tablets.
6. **The slot-9 practice story is prototype content.** It is not one of the
   eight client sessions; the client should confirm whether it ships.
7. **Emoji game icons in headless captures** appear as boxes because the capture
   harness has no emoji font; confirm the real glyphs on the authorized device
   pass.

### Client sign-off required

- Session 1: “A Loving Family” vs “Home Sweet Home in Quezon”, and the
  app-written LEARN heading “The Main Idea and Key Details”.
- Session 8: the question-1 answer wording vs the story's wording (both
  preserved).
- App-written hints, explanations, distractors and game framing.
- Four older Cebuano entries (`friendly`, `something`, `tried`, `would`) still
  need native-speaker review.
- Whether the slot-9 practice story should ship.
- Confirmation that the delivered Individual/Partner Mode behaviour meets the
  client's expectation: one reader in Individual Mode, two named readers and
  explicit turn-taking in Partner Mode, with hidden reader records retained.

---

## 12. Acceptance status and next action

**Acceptance status: CONDITIONALLY ACCEPTED for client content review.**

- **Accepted within the authorized scope:** all eight sessions, all eight
  designated games, Individual/Partner Mode, content fidelity,
  progression/scoring integrity, learner attribution, the full LEARN → PROGRESS
  journey, offline operation, formatting, static analysis, 254 automated tests,
  the source audit and the 117-capture visual review.
- **Not accepted for release yet:** on-device QA, release build/signing and the
  open client decisions above have not been completed.

**Device-test readiness:** the app is ready for a controlled Android test pass
at the project level — automated tests, content audit, generator determinism and
visual review are complete. No APK has been built, installed or run on a device
because that authorization has not been given. The prepared checklist is
`review/CONTROLLED_ANDROID_TEST_CHECKLIST.md`.

**Next action:** send this report and the six sign-off items in section 11 to the
client. After the client confirms the source discrepancies and mode expectation,
authorize a controlled Android test pass on the target device; only after that
pass and a release keystore should a release APK be built.

**Supersedes:** the 2026-11-04 pre-mode version of this report and
`review/FINAL_AUDIT_REPORT_SESSION_FLOW.md`. Those described the earlier
pair-only, 239-test state and are retained as history.
