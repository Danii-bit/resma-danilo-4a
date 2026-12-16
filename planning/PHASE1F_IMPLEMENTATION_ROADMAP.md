# Phase 1F — Implementation Roadmap (Approval-Only)

All phases are provisional. No implementation has started. Explicit approval is required at each gate.

## Phase 1 — Audit and Baseline

- Status: In progress / complete documentation pending review.
- Objectives:
  - Complete source inventory.
  - Complete educational logic audit.
  - Complete performance investigation.
  - Establish no-modification guarantee.
- Prerequisites:
  - Access to AppDev_v2.
- Deliverables:
  - `PHASE1_AUDIT_SUMMARY.md`
  - `PHASE1A_SOURCE_INVENTORY.md`
  - `PHASE1B_EDUCATIONAL_LOGIC_AUDIT.md`
  - `PHASE1C_PERFORMANCE_AUDIT.md`
  - `PHASE1D_FLUTTER_TARGET_ARCHITECTURE.md`
  - `PHASE1E_SAVE_MIGRATION_PLAN.md`
  - `DECISION_LOG.md`
- Tasks:
  - Source inventory and evidence recording.
  - Technical plan assembly.
- Tests/acceptance:
  - Audit files complete and cross-reference paths.
  - No AppDev_v2 modifications.
- Risks:
  - Some behavior states remain unverified because Godot tests were not executed.
- Rollback:
  - N/A; audit can be revised.
- Effort (provisional): 3-5 days.
- Approval gate: User approves audit and migration plan.

## Phase 2 — Architecture and Migration Approval

- Objectives:
  - Fix scope decisions:
    - all 8 game IDs vs 5
    - migration offer vs fresh start
    - audio approach
    - audio sample pre-generation
  - Final data contracts.
  - Acceptance criteria and performance thresholds.
- Prerequisites: Phase 1 approval.
- Deliverables:
  - Updated decision log and architecture doc.
  - Test acceptance list.
- Tasks:
  - Scenario review with user.
  - Define thresholds.
  - Lock package name.
- Tests/acceptance:
  - Written approval.
- Risks:
  - Unresolved educational content (only story 1 present).
- Rollback:
  - Revise docs; no code.
- Effort (provisional): 2-4 days.
- Approval gate: User approves architecture and roadmap.

## Phase 3 — Flutter Project Foundation

- Objectives:
  - Initialize clean Flutter project in `AppDev_v3`.
  - Shell, portrait-first layout, navigation, bottom nav, modal system.
- Prerequisites:
  - Phase 2 approval.
  - Flutter SDK and toolchain validation. (Not yet validated; must verify before implementation.)
- Expected files/modules:
  - `app/lib/main.dart`
  - `app/lib/shell/*`
  - `app/lib/theme/*`
  - `app/lib/navigation/*`
  - tests `app/test/widget/*`
- Tasks:
  - `flutter create`.
  - Repository structure by module.
  - CI scripts (if approved).
  - Logging, lint.
- Tests/acceptance:
  - clean startup at 360x800, 390x844, 412x915, 430x932.
  - navigation tests.
  - modal geometry tests.
  - development build.
- Risks:
  - Flutter/SDK version drift.
  - Accidental modification of audited path.
- Rollback:
  - Delete `AppDev_v3` app subdirectory while keeping planning docs; reinitialize.
- Effort (provisional): 1-2 weeks.
- Approval gate: verified development build.

## Phase 4 — Avatar and Visual Foundation

- Objectives:
  - Modular avatar layers and combinations.
  - Storybook environment renderers.
- Prerequisites: Phase 3.
- Expected modules:
  - `avatar/model`
  - `avatar/render`
  - `environment/*`
  - tests for combinations and persistence
- Tasks:
  - Port validation set from `RQ.default_avatar`.
  - Skin tones, hair, outfit, accessory options.
  - Shared light/shadow.
  - Static scene caching.
- Tests/acceptance:
  - all documented combinations render.
  - persistence independent by learner.
- Risks:
  - Performance regressions from painter usage.
- Rollback:
  - keep avatar renderer behind feature flag.
- Effort (provisional): 2-3 weeks.
- Approval gate: customization combinations verified.

## Phase 5 — Educational Experience

- Objectives:
  - Existing stories, activities, game routes, scoring, result, progression, rewards, learner separation.
- Prerequisites: Phase 4.
- Tasks:
  - Port `StoryText` equivalent and story validation.
  - Implement activity host and feedback modal.
  - Implement all approved games.
  - Implement game content contract.
  - Implement journey path.
- Tests/acceptance:
  - entire learning flow and critical regressions.
- Risks:
  - Content only available for story 1; later stories may expose bugs.
- Rollback:
  - game feature flags per ID; learning flow fallback gating.
- Effort (provisional): 3-5 weeks.
- Approval gate: integration flow and game results pass.

## Phase 6 — Offline Content and Persistence

- Objectives:
  - Local saves, learner separation, validation, recovery, optional migration adapter.
- Prerequisites: Phase 5.
- Tasks:
  - Atomic save service.
  - Migration adapter (approved version only).
  - hard reset.
  - Invalid save recovery.
- Tests/acceptance:
  - progress survives restart; no internet.
  - invalid saves do not destroy progress.
  - migration preserves or refuses safely.
- Risks:
  - Godot storage inaccessibility.
- Rollback:
  - quarantine data and revert to prior save.
- Effort (provisional): 1.5-3 weeks.
- Approval gate: persistence tests and migration results.

## Phase 7 — Performance and Regression Testing

- Objectives:
  - Physical Android profiling and optimization.
- Prerequisites: Phase 6.
- Tasks:
  - Performance tests on at least one low-end and one mid-range Android device.
  - Compare to baseline.
  - Cache paintings, optimize transitions, throttle animation.
- Tests/acceptance:
  - targets approved by user; deviation approved.
- Risks:
  - no measured legacy FPS; comparison only artifact/runtime new baseline.
- Rollback:
  - simplify transitions, reduce effects.
- Effort (provisional): 1-2 weeks.
- Approval gate: performance evidence recorded.

## Phase 8 — Release Candidate

- Objectives:
  - release config, final checklist, documentation, explicit approval.
- Prerequisites: Phase 7.
- Tasks:
  - release build config.
  - complete asset license doc.
  - manual QA.
- Tests/acceptance:
  - final feature checklist.
- Risks:
  - signing, app package naming.
- Rollback:
  - stop before release.
- Effort (provisional): 0.5-1.5 weeks.
- Approval gate: user explicitly authorizes APK generation.

## Dependencies and sequencing

- Phase 1 before all.
- Phase 3 before UI/visual.
- Phase 5 before persistence.
- Performance cannot be certified until physical integration.

## Approval requirements

Each phase must stop and report before implementation. Milestones requiring explicit user approval:
- end Phase 1
- end Phase 2
- Flutter init
- Feature completion
- Migration scope
- Release build.
