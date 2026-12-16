# Phase 1E — Save Migration and Data Compatibility Plan

## 1. Existing save format summary (Godot v3)

Location: `user://readquest_save.json`, backup: `user://readquest_save.bak.json`.

JSON schema (version 3):

```json
{
  "version": 3,
  "player_1": { "index", "name", "gender", "avatar", "customised" },
  "player_2": { ... },
  "pair_ready": true,
  "team": {
    "unlocked_story": 1,
    "best_scores": { "1": 0.8 },
    "activity_results": { "1": [ ... ] },
    "completed_stories": ["1"],
    "attempts": { "1": 2 }
  },
  "rewards": { "stars": 0, "coins": 0, "badges": [] },
  "students": {
    "active_id": "s1",
    "next": 3,
    "slots": { "1": "s1", "2": "s2" },
    "list": [ { "id", "name", "grade", "gender", "avatar", "customised", "created_at" } ],
    "progress": { "s1": { ... } }
  }
}
```

Per-student record:

```json
{
  "stories": { "1": { "attempts", "best", "latest", "completed", "at" } },
  "skills": { "sentence_meaning": { "attempts", "questions", "correct" } },
  "vocab": { "river": { "opens", "at" } },
  "history": [ { "kind", "text", "score", "at" } ],
  "games": { "story_match": { "plays", "best", ... } },
  "games_by_story": { "1": { "story_match": { ... } } }
}
```

## 2. Migration chain in existing Godot app

- v1: pair-only save. v2 adds students. v3 adds per-game records within students.
- v2 saves migrate by creating student entries and missing fields.
- v1 saves create learners from pair names/genders/avatars and credit team history to the first reader.
- Pair layer is never removed by migration.
- Partial or empty student blocks are handled (currently `blank_student_progress` supplies a base record; nested fields may need normalization).

## 3. Compatibility decision

Flutter cannot read Godot's `user://` JSON directly in a reliable, supported way on Android because:
- Godot stores files in app-private internal storage.
- Android scoped storage prevents another app or a relocated app from reading the old private data unless explicitly exported by the old app.
- The two apps have different package IDs (`com.qtales.grade4` for Godot; proposed `com.qtales.appdev3` or similar), so application-private storage is not shared.

Therefore, AppDev_v3 will **not** promise automatic silent import of an AppDev_v2 save. The recommended strategy is a documented non-destructive manual bridge:

1. Phase 8/add-on only if approved: provide a standard JSON export from AppDev_v2 that saves/writes a file the user can share.
2. AppDev_v3 provides an import screen that accepts that exported JSON (share sheet or file picker) and runs a schema validator.
3. On validation failure, the original remains untouched and the app starts with an empty state.
4. AppDev_v3 never writes to AppDev_v2 storage or runs AppDev_v2.

If migration is not approved or is technically impossible, AppDev_v3 initializes fresh. This is an acceptable safety-first outcome, provided users are notified.

## 4. Mapping table

| Godot v3 field | Flutter equivalent |
|---|---|
| `version: 3` | `schemaVersion: int` |
| `player_1/player_2` | `PlayerProfile` (slot 1,2) |
| `pair_ready` | `PairState.ready` |
| `team.unlocked_story` | `ProgressionState.unlockedStory` |
| `team.best_scores` | `StoryProgress.bestScore` |
| `team.activity_results` | `StoryActivityResults` |
| `team.completed_stories` | `Set<int> completedStories` |
| `team.attempts` | `StoryProgress.attempts` |
| `rewards.stars/coins/badges` | `RewardState` |
| `students.list` | `List<StudentProfile>` |
| `students.slots` | `Map<int,String> slotStudentIds` |
| `students.active_id` | `activeStudentId` |
| `students.progress` | `Map<String, StudentProgress>` |
| per-story attempts/best/latest/completed | `StudentStoryProgress` |
| per-skill totals | map keyed by `Skill` enum |
| vocab | map word -> counts |
| games | map game ID -> `StudentGameProgress` |
| games_by_story | map story ID -> map game ID -> `StudentGameProgress` |

Every `student_id` is an identity, not index-based. Names are normalized for lookup but the stored student ID is authoritative.

## 5. Migration adapter requirements

- Pure Dart function:
  `MigrationAdapterV2toV3.importV3(json) -> Result<SaveState, MigrationFailure>`
- Prefer migration success when required fields exist, partial otherwise.
- Fill blank records for missing optional fields.
- Normalize game IDs and skills known by registry only.
- Invalid game IDs are dropped with diagnostics; valid games remain.
- Clamp scores 0–1.
- Clamp story IDs to 1–8.
- Handle older saves (version 1/2) by simulating the existing migration chain in Dart.
- Never overwrite existing Flutter save without explicit user action.
- Always preserve the imported original file.

Rollback:
- Save adapter result in separate "imported" file.
- Optional "revert to default" and restore previous Flutter save.
- Backup before import.

## 6. Corruption recovery

- Load primary JSON; if invalid, load backup.
- Validate schema version; migrate if older, reject if future unsupported.
- Run domain validation:
  - pair shape, avatar options, scores, students, no dangling references
- On failure, present a recoverable-state error; keep raw data in quarantine.
- Do not silently delete original progress.

## 7. Offline, integrity, and security

- No cloud dependency.
- Save locally as JSON/UTF-8.
- File permission scoped to app directory.
- No learner credentials or personal identifiers beyond user-chosen names/avatars.

## 8. Unresolved decisions

- Whether to modify Godot app to provide a JSON export (still read-only for this audit; future approval required).
- Whether AppDev_v3 package seeds/supports a migration from raw Godot file.
- Whether users accept starting fresh, which may be the safest supported outcome.
- Whether any real learner progress exists in the Godot app at launch (unknown).
- Whether future releases retain v1/v2 adapters or drop support.
- Whether a common backup scheme (external app file sharing) is needed for Android 11+ file picker access.

## 9. Risk assessment

| Risk | Impact | Mitigation |
|---|---|---|
| No access to old storage | Migration impossible | Start fresh + optional export if later approved |
| Corrupt Godot save | Data loss | Validate both primary and backup; quarantine |
| Schema mismatch | Crash or missing progress | Defensive deserialization and tests |
| Student merging by name | Wrong analytics | Preserve student IDs; normalize names only for lookup |
| Game IDs/stories change | analytics incompatibility | Keep IDs and story IDs stable |
- `0.8` threshold float | boundary errors | Compare with epsilon |
