# Phase 1 Audit Summary — Q-Tales AppDev_v3 Migration Plan

## 1. Verified state of AppDev_v2

- Root: `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v2\readquest`
- Engine: Godot 4.7.2 stable.
- Codebase: 59 GDScript files, ~20,952 lines, 24 scenes.
- Content: 8 stories by JSON; only story 1 has full educational content; stories 2–8 remain explicitly marked `content_ready=false`.
- Godot app uses GL Compatibility renderer, no external third-party art/audio, and two variable OFL fonts.
- Build artifact baseline: `Q-Tales-Client-Universal.apk` = 79,414,097 bytes (≈75.74 MiB).
- No previous authored audit report was found in the Godot project.

## 2. Confirmed educational defects and severity

- F-B-002: non-atomic save writes, high severity. Recovery risk.
- F-B-003: student progress schema not fully normalized (`games_by_story` missing from blank), medium severity.
- F-B-004: unnecessary learner event emission, medium severity.
- F-B-006: game availability edge handling for malformed authored content, medium severity.
- F-B-008: documentation/game-count ambiguity (5 stated vs 8 implemented), medium scope ambiguity.
- F-B-012/013/014: content markup, skill metric, and name-based collisions, medium severity.
- No fatal runtime defect has been proven because the Godot tests were intentionally not executed in this audit.
- Scope risk: only story 1 supplies full educational content though the learning-loop engine is built for 8.

## 3. Performance evidence and unknowns

Measured:
- APK Universal size: 79,414,097 bytes (≈75.74 MiB).
- Engine renderer: GL Compatibility.
- Export excludes tools/docs/build/md, but does not use Gradle or compressed native libs.
- No bitmaps or bundled audio; Proc-game/procedural rendering cost lives in GDScript.

Unmeasured:
- startup, frame pacing, transition latency, memory growth, extended session behavior.
- The legacy performance probe (`tools/perf_probe.gd`) provides a suitable source-level method but was not run.

Source-level risks:
- many `_draw` and `queue_redraw` surfaces,
- map terrain complexity,
- procedural avatar animation,
- repeated scene swaps and audio synthesis,
- unbuffered JSON writes and autosaves every frame while dirty.

These are hypotheses subject to future measurement, not conclusive diagnoses.

## 4. Proposed Flutter architecture

- Dart/Flutter, portrait-first responsive shell.
- Widgets for UI, CustomPainter for procedural avatars/environment/games, cached static surfaces.
- No engine/game package without documented necessity.
- Pure Dart educational services separated from widgets.
- Versioned JSON save with atomic writes and recovery.
- Offline bundled content JSON.
- Unit, widget, integration, and regression tests.

## 5. Avatar and 2.5D rendering strategy

- Maintain the same 2.5D concept with one shared light/shadow direction.
- Static scenery cached rather than repainted each frame.
- Explicit animation tickers for markers, avatars, feedback bursts only.
- Avatar components validated and generated procedurally.
- Parallax restrained and testable.

## 6. Save migration and offline plan

- Existing Godot v3 JSON schema documented.
- Flutter cannot automatically read Godot's app-private storage.
- Strategy: manual/bridged option (if GUI export is later approved) or fresh-start default.
- All imported data validated and quarantined on failure.
- No AppDev_v2 storage will be rewritten.

## 7. Complete phased implementation roadmap

See `PHASE1F_IMPLEMENTATION_ROADMAP.md`. All phases include objectives, expected modules, tests, risks, rollback, effort (provisional), and approval gates. Implementation is forbidden until Phase 2 gates pass and the user explicitly approves.

## 8. Acceptance criteria and unresolved decisions

Acceptance criteria include:
- complete learning flow,
- all game valid start/completion/result/exit,
- scores and unlock match rules,
- no duplicate rewards,
- learner profile separation,
- responsive sizes,
- offline and save reliability,
- profile-driven avatar changes,
- measured performance targets.

Unresolved decisions:
- user approves migration strategy and scope,
- whether all 8 game IDs are preserved,
- package name and release signing,
- whether app needs landscape support/focus parity,
- user-approved numerical performance thresholds after baseline,
- whether Godot export support for user data is added later.

## 9. Generated documentation exact paths

- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1_AUDIT_SUMMARY.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1A_SOURCE_INVENTORY.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1B_EDUCATIONAL_LOGIC_AUDIT.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1C_PERFORMANCE_AUDIT.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1D_FLUTTER_TARGET_ARCHITECTURE.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1E_SAVE_MIGRATION_PLAN.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\PHASE1F_IMPLEMENTATION_ROADMAP.md`
- `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\planning\DECISION_LOG.md`

## 10. Confirmation of AppDev_v2 status

No files, directories, metadata, caches, save data, imported resources, or artifacts inside `AppDev_v2` were modified, deleted, renamed, moved, overwritten, or regenerated. Read operations only included directory listings and text/binary file reads/checksum/classification, plus a Godot `--version` check. No Flutter project was created in AppDev_v2.

Audit and planning phase is complete and stopped pending explicit user approval.
