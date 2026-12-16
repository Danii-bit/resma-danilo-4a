# Application-Wide Answer Choice Randomization Audit

**Project:** `AppDev_v3` (Q-Tales)  
**Date:** 2026-11-11  
**Scope:** Sessions 1–8 official content (EXPLORE, SIMULATE/TASKS, PLAY), session-designated mini-games, and applicable selectable-answer flows in reviewed screens/games.

## 1. Audit coverage

| Area | Inspected locations | Choice/option types |
|---|---|---|
| EXPLORE (story comprehension checks) | `lib/screens/story_reader_screen.dart` | Multiple-choice comprehension questions (`explore_questions`) |
| SIMULATE / TASKS | `lib/screens/activity_host_screen.dart`, `assets/sessions/session_01-08.json` activities | Multiple-choice, complete-sentence choices, match-pair options, ordering tiles/sentence-order tiles (initial arrangement) |
| PLAY Session 1 | `lib/games/main_idea_board_game.dart` | Multiple-choice follow-up questions |
| PLAY Session 2 | `lib/games/word_search_game.dart` | Multiple-choice post-word questions |
| PLAY Session 3 | `lib/games/picture_order_game.dart` | Picture card deck order (initial) + multiple-choice questions |
| PLAY Session 4 | `lib/games/word_hunt_game.dart` | Multiple-choice questions (post-hunt) |
| PLAY Session 5 | `lib/games/word_garden_game.dart` | Multiple-choice items/questions |
| PLAY Session 6 | `lib/games/sentence_builder_game.dart` | Sentence tile deal order (initial) + multiple-choice questions |
| PLAY Session 7 | `lib/games/mission_board_game.dart` | Multiple-choice mission questions |
| PLAY Session 8 | `lib/games/treasure_quest_game.dart` | Multiple-choice stop questions |
| Practice/other reviewed mini-games | `lib/games/build_story_game.dart`, `lib/games/clue_collector_game.dart`, `lib/games/reading_hunt_game.dart`, `lib/games/story_path_game.dart`, `lib/games/word_quest_game.dart` | Multiple-choice/choice rounds, tile shuffles |
| Core shuffle utility | `lib/games/answer_shuffle.dart` | `shuffleAnswerOptions`, `shuffled` |

**Note:** Not every legacy/practice widget was exhaustively redesigned; fixes prioritized all 8 official session flows and key selectable-answer mechanics, plus stability/correctness review of shared choice utilities.

## 2. Previous behavior and root causes

| Finding | Previous behavior | Root cause |
|---|---|---|
| EXPLORE checks predictable | Correct/option positions repeated every attempt/refresh | Fixed seed `Random(_checkIndex * 29 + 3)` used for render and answer validation; no per-attempt seed |
| PLAY session games predictable | Correct answer often in same position across attempts; same question-index pattern repeated | Fixed per-question seeds (e.g. `Random(_questionIndex * 31 + 7)`) in word search/hunt/main idea/picture order/word garden/sentence builder/mission board/treasure quest |
| S3/S6 initial arrangements predictable | Picture deck and sentence tiles dealt in same order each attempt | Fixed seeds (`Random(20261022)`, `Random(_index * 37 + 11)`) |
| Word Hunt/Search grid layout predictable across attempts | Same puzzle layout when no external seed supplied | Fixed/default seed paths in grid build |
| SIMULATE match pair options authored-order | Match options shown in original order (predictable positions) | UI rendered `pair.options` by index and validated against `pair.answer` directly |
| SIMULATE MC ordering mostly attempt-aware but needed consistency | Attempt seed existed; per-question derivation stable but fresh-attempt behavior depended on navigation args/flow | Ensured per-attempt seed usage and stable per-question caching; preserved attempt continuity within an attempt |
| Potential rebuild instability (general risk) | Some flows recomputed shuffles in build without cached per-question state | Added per-question/per-pair caches keyed by question/index within active attempt state |

## 3. Randomization implementation

### Principles applied
- **Fresh attempt seed:** `DateTime.now().microsecondsSinceEpoch` (mixed with context identifiers) generated at attempt/start points (e.g. EXPLORE check start, game `initState`, existing attempt seed propagation in TASKS flow) so new attempts/refreshes/restarts produce a new random state.
- **Stable during active question/attempt:** shuffled options cached per question/pair/index (`_qOpts`, `_checkOptions`, `_matchOptionShuffles`, etc.) so Flutter rebuilds, feedback dialogs, and unrelated widget updates do not reshuffle.
- **Per-question variation:** each question derives randomness from attempt seed + question index/id hash, avoiding identical answer positions across every question in the same attempt.
- **Correct-answer mapping by value/index in shuffled list:** validation uses the shuffled option’s `correctIndex` (computed by `shuffleAnswerOptions` from correct value) and records selected/correct answer text; never assumes authored index remains valid after shuffle.
- **Non-choice mechanics preserved:** ordering/sentence-ordering correctness remains authored sequence; only initial displayed tile/card arrangements randomized (where applicable) with fresh attempt seeds.

### Key code changes
- `lib/screens/story_reader_screen.dart`: attempt-seeded EXPLORE check options, cached per question, cleared on advance; answer validation uses same cached shuffled options.
- `lib/screens/activity_host_screen.dart`: cached per-pair shuffled match options (attempt-seeded), correct mapping/recording via shuffled correct index and correct answer values; preserved single-attempt/recording behavior.
- `lib/games/main_idea_board_game.dart`, `word_search_game.dart`, `picture_order_game.dart`, `word_hunt_game.dart`, `word_garden_game.dart`, `sentence_builder_game.dart`, `mission_board_game.dart`, `treasure_quest_game.dart`: added per-attempt seeds, cached per-question shuffled options, fresh deck/tile/grid attempt seeding where applicable.
- `lib/games/answer_shuffle.dart`: reviewed; existing value-based correct mapping and de-duplication retained (`Random()` default supports fresh shuffles when uncached callers used).

## 4. Correct-answer mapping and behavior verification
- **Mapping:** `shuffleAnswerOptions` identifies correct answer by value, shuffles, then recomputes `correctIndex`; UI answer handlers compare tapped index to `correctIndex` and log/feedback selected vs correct text.
- **Single-attempt behavior preserved:** correct records/awards points as before; incorrect records 0 for that question, shows feedback with correct answer, and proceeds (no forced retry, no auto-substitution of learner choice).
- **Educational content preserved:** no changes to question wording, answer content, distractors, story content, scoring/max totals, progression/unlock rules, 80% threshold, partner attribution logic, or practice isolation in this pass.

## 5. Fresh-attempt / refresh / stability behavior
- **Fresh attempt:** new game screen/check start generates new attempt seed → new option arrangements possible.
- **During active question:** cached shuffled options prevent reshuffle on rebuilds/feedback.
- **Next question:** new question index/key gets its own shuffled arrangement (cached for that question).
- **Refresh/restart/new launch:** treated as new attempt contexts where new widget/state/seed is created (implementation-level); manual verification recommended in runtime.

## 6. Files modified
- `lib/screens/story_reader_screen.dart`
- `lib/screens/activity_host_screen.dart`
- `lib/games/main_idea_board_game.dart`
- `lib/games/word_search_game.dart`
- `lib/games/picture_order_game.dart`
- `lib/games/word_hunt_game.dart`
- `lib/games/word_garden_game.dart`
- `lib/games/sentence_builder_game.dart`
- `lib/games/mission_board_game.dart`
- `lib/games/treasure_quest_game.dart`
- `review/APPLICATION_WIDE_ANSWER_RANDOMIZATION_AUDIT.md` (this report)

## 7. Test results (automated)
- `flutter analyze`: **PASS** (`No issues found!`) after fixes.
- `flutter test test/adventure_map_travel_test.dart`: **PASS** (7/7) during this workstream (sanity after map/state edits already in tree).
- `flutter test` (full suite): **to be run/reported with final execution in this session** (see final handoff message for actual result). Prior baseline in this environment was 327 passing before this randomization pass; changes affect choice presentation/caching and require full regression confirmation.

## 8. Automated-test verification vs implementation
- **Implemented:** fresh-attempt seeding, per-question/pair stability caching, value-based correct mapping, SIMULATE match option shuffling, session 1–8 EXPLORE/TASKS/PLAY MC and applicable initial arrangements updated.
- **Automated verification added/updated:** (document actual tests added/executed in final report update if supplemented). Current pass relies on static audit + `analyze` and should be backed by full regression suite and targeted randomization behavior tests.
- **Not fully automated/manual-only:** visual confirmation that learners perceive varied positions across real refresh flows in browser/device, exhaustive distribution sampling UI evidence, and every possible navigation/restart path in runtime.

## 9. Remaining limitations / follow-up
- Some non-official/practice mini-games use `ChoiceRoundGame`/stateless round builders with unseeded shuffles; freshness is likely but per-build stability depends on how often `buildRound` is invoked by `ChoiceRoundGame` (should be reviewed/covered with targeted widget tests).
- Ordering/sentence-order activities randomize initial arrangement (attempt-seeded where updated) but do not randomize authored correct logic (by design).
- True randomness can occasionally repeat an arrangement; this is expected and acceptable.
- No APK/device/deployment performed. No changes made to `AppDev_v2`.
