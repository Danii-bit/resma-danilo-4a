# Phase 1B — Educational Logic and Defect Audit: Q-Tales AppDev_v2

This document traces the intended `READ -> ACTIVITIES -> GAME -> RESULT` flow and records verified behavior, source observations, risks, and defects for implementation parity in AppDev_v3.

## 1. Verified educational flow

### 1.1 High-level flow

1. Welcome (no people/avatars in the scene; enforced by smoke test scanning node types).
2. Pair setup and avatar customization for reader 1 and reader 2.
3. Pair confirmation.
4. Adventure Map.
5. Select a story.
6. Story intro.
7. Story reader with tappable vocabulary.
8. Five activity types:
   - `main_idea`
   - `detail`
   - `ordering`
   - `sentence_meaning`
   - `inference`
9. Result screen:
   - `>= 80%` (`0.8`) -> STORY COMPLETE, rewards, next story unlocks.
   - `< 80%` -> KEEP PRACTICING, per-skill breakdown, retry. Nothing is permanently blocked.
10. Optional journey (PLAY THE ADVENTURE):
   - Story intro -> read -> five activities -> the session's designated game -> result.

### 1.1.1 Journey order correction (verified against source, 2026-10-16)

`README.md` describes the journey as `read -> games (two rounds, rotating) -> activities -> score`.
The **current source is different** and is the authority:

- `scripts/games/journey.gd` `steps()` returns: `read`, `activities`, `game`, `result`.
- `scripts/games/session_game.gd` designates **exactly one game per story**, no rotation and no
  fallback: story 1 Story Match, 2 Reading Hunt, 3 Word Quest, 4 Build The Story, 5 Adventure Maze,
  6 Story Path, 7 Clue Collector, 8 Story Maker.
- The game therefore runs **after** the comprehension activities and **before** the result screen.
- The activities remain the only thing that decides the 80% result.

AppDev_v3 implements this verified order, not the README's older description.

Games are explicitly practice-only in the current model. They are scored, recorded, and badged, but cannot unlock or complete a story and cannot alter team progress. This rule must be preserved.

### 1.2 Verified logic in `RQ.record_attempt`

Relevant location: `scripts/managers/readquest_core.gd`, `record_attempt`.

Verified behavior:
- 5 activities contribute equally (20% each).
- Score = correct / total.
- `is_new_best` = current score > prior best score.
- Best score is retained and only improved.
- Activity results are replaced only for a new best.
- Attempt counter increments every time.
- Required score is read from story JSON, default `0.80`.
- Passed if best now >= required - `0.0001`.
- Rewards are only awarded on first pass and only for a new best score.
- Story 1+1 unlocks if pass and story has a successor.
- Team progress updates first; learner analytics are credited afterward via `_credit_story`.
- `session_results` is set for the result screen.

Educational parity requirement for Flutter: preserve exact threshold semantics (`>= 0.8 - 0.0001`), best-score retention, attempt counts, and reward idempotency.

### 1.3 Learner layer

Verified behavior:
- Pair layer remains the authority for unlocks, best scores, stars, coins, and badges.
- Student registry stores per-learner analytics separately.
- Active learner receives credit for each story attempt and game play.
- Student records are matched case- and space-insensitively by name.
- Re-running setup does not create duplicate learners (`ensure_students_for_pair`).
- Rename conflicts are refused.
- Avatar changes mirror to the occupied reader slot.
- V1/V2 saves migrate without loss; v1 history is credited to the first reader.
- Game results capture `student_id` when `GameSession.start` is called.
- Adventure game skills fold into the same skill totals as activities.

### 1.4 Rewards and replay protection

Verified behavior:
- `Rewards.award_story` is only called on pass and new best.
- Replaying a passed story does not farm rewards if best score is not improved.
- Idempotent per story.
- Game completion badges are only awarded on first play and completion.

## 2. Game registry and routing

### 2.1 Game definitions

The game registry contains 8 adventure games, not only the five initially named in some external descriptions:

| Game ID | Scene route | Primary skill |
|---|---|---|
| `story_match` | `story_match` | `sentence_meaning` |
| `reading_hunt` | `reading_hunt` | `detail` |
| `word_quest` | `word_quest` | `vocabulary` |
| `build_story` | `build_story` | `sentence_meaning` |
| `adventure_maze` | `adventure_maze` | `inference` |
| `story_path` | `story_path` | `inference` |
| `clue_collector` | `clue_collector` | `detail` |
| `story_maker` | `story_maker` | `ordering` |

Game IDs are written into save and analytics records, so they must remain stable across versions.

### 2.2 Game play behavior

`GameSession` tracks:
- game, story, student identity captured at start
- answered, correct, incorrect
- hints used
- per-skill attempts and correctness
- completion
- elapsed time
- score based only on correctness, never speed

Every game converts its result through the same `GameResult` shape. This is a key architecture requirement for Flutter parity.

### 2.3 Content readiness

`GameContent.can_play()` returns false for stories where `content_ready=false` and no authored content is supplied. For story 1, game content exists for all 8 games. For stories 2–8, gameplay is unavailable. This is intentional in the existing project, not a game bug.

## 3. Save and persistence behavior

Verified save:
- File: `user://readquest_save.json`
- Backup: `user://readquest_save.bak.json`
- Save version: `3`
- Save format is JSON with pair layer, team layer, rewards, and student layer.
- Migration chain: v1 -> v2 -> v3, without deleting prior pair data.
- Debounced autosave delay: `0.35` seconds.
- Flush on tree exit.
- Reset all progress removes learners and invokes hard reset.
- Wipe remove uses `DirAccess.remove_absolute` on the save path.

Important storage caveat for Flutter: Godot's `user://` path is private app storage. Flutter does not have direct access to it under Android scoped storage. Migration therefore requires an explicit export/import bridge or a conscious decision to start fresh.

## 4. Finding register

Statuses: confirmed, suspected, resolved, unverified. No Godot tests were run in this audit; the findings below are source- and artifact-based.

| Finding ID | Area | Location | Evidence / status | Severity | Recommendation for AppDev_v3 |
|---|---|---|---|---|---|
| F-B-001 | Content scope | `data/stories/*.json` | Stories 2–8 have `content_ready=false`, one page, zero vocabulary, zero activities, no game content. Only story 1 is a full educational unit. Status confirmed. | High (scope gap) | Treat as known content dependency. Do not block engine migration, but preserve placeholders and availability rules until client legends are supplied. |
| F-B-002 | Save durability | `save_manager.gd:37-44,101-107` | `flush()` calls `_write()` twice with the same payload, first to save, then to backup. `_write()` does not use temporary-file or atomic rename. Status confirmed source observation. | High | Implement atomic write (temporary file + fsync/read-back + rename), checksum, schema version, and rollback. |
| F-B-003 | Save layer initialization | `readquest_core.gd blank_student_progress()` and `record_game_result` | `games_by_story` is not present in `blank_student_progress()`, but `record_game_result` uses `a.get("games_by_story", {})`. Functional but inconsistent model normalization. Status confirmed. | Medium | Define one fully normalized per-student schema that always includes `games_by_story`. |
| F-B-004 | Student model update path | `readquest_core.gd:969` | `record_game_result` emits `active_student_changed(sid)` even though the student may not have changed. Status confirmed source observation. | Medium | Emit identity events only on real transitions; avoid UI rebuild side effects. |
| F-B-005 | Subjective scoring assumptions | `readquest_core.gd` damage? Read-only. Game scoring is correctness-only by documented design. Status intentional. | Low | Preserve "no speed penalty" scoring rule. Do not optimize for speed in Flutter. |
| F-B-006 | Game availability edge case | `game_content.gd:_authored`, `_has_authored` | If a content_ready story claims `game_content` but it is malformed, `_authored` filters individual non-dictionary entries; other games still derive fallback content. Status suspected based on shape. | Medium | Add schema validation and explicit unavailable states. Surface invalid game content as non-fatal diagnostic; never crash. |
| F-B-007 | Smoke test naming mismatch | `tools/smoke_test.gd` uses results with `activity_id` `s1_detective`, while README uses similar terms. Tests assume exact activity ordering. Status unverified because tests were not executed. | Low | Do not import test expected IDs into Flutter as production assumptions; revalidate activity IDs from JSON. |
| F-B-008 | Game count discrepancy | README section 4 says "five adventure games"; `GameRegistry.DEFS` defines 8. QA audit exercises all 8. Status confirmed. | Medium (scope ambiguity) | Explicitly approve whether all 8 must be migrated or only the original 5. Current recommendation: migrate all 8 because game IDs and results are in analytics/read/create references. |
| F-B-009 | No per-word correctness model | `vocab_stats`, README section 8 | Vocabulary progress counts exploration only and has no correctness metric. Status confirmed. | Low (design clarity) | Preserve "exploration only"; do not invent per-word correctness. |
| F-B-010 | Completion judged separately | `_credit_story` uses learner own best for learner completion, while pair unlock uses pair best. Status confirmed. | Medium | Maintain both concepts in Flutter analytics to avoid collapsing learner achievement into team unlock. |
| F-B-011 | Save version documentation | README calls learner profiles "save version 3" and core code does too. Status confirmed. | Low | Use v3 mapping as migration source. |
| F-B-012 | Content markup | README documents BBCode sanitization; `StoryDB._validate` cleans once. Status confirmed source observation. | Medium | Port a single import-time cleaning pipeline, not scattered string replacement. |
| F-B-013 | Godot analytics numerical issues | `student_summary` counts skill keys including non-comprehension skills such as `vocabulary`. Status confirmed source observation. | Medium | Define exact skill metric rules and locked regression tests before reimplementation. |
| F-B-014 | Pair matching by name | `find_student`, `ensure_students_for_pair` | Name matching only, no persistent device identifiers or birthdate. Status confirmed intended. | Medium | For a shared classroom device, name collision handling must be explicit and avoid accidental record merging. |

## 5. Defects not confirmed / unresolved

- All test suites (smoke, nav, story text, students, game tests) are source-available, but their runtime outcomes were not executed for this audit. Any defect claim based solely on the README test counts is `unverified`.
- No source-level performance implementation changes were made; lag is not conclusively diagnosed (see Phase 1C).
- No user data was inspected.
- No comparison was made against a prior external audit because none was found in AppDev_v2. (The numbered files in `AppDev_v2` root are asset credits/source copies, not audit reports: `1`/`55` mirror `ASSET_CREDITS.md`; `293`/`401` mirror project source.)

## 6. Preserve-by-default rules for Flutter migration

- Do not simplify activity engine.
- Do not change 80% threshold or best-score logic.
- Do not remove games.
- Do not merge learner records.
- Do not alter rewards or unlocks.
- Do not invent new story content.
- Every intended deviation must be logged in `DECISION_LOG.md` and approved before implementation.
