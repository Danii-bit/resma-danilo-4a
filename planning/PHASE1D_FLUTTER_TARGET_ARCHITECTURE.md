# Phase 1D — Flutter Target Architecture for AppDev_v3 (Planning Only)

## 1. Architecture decision

Flutter and Dart are the confirmed application framework. This architecture does not assume Flutter automatically solves the legacy performance issues. All rendering, persistence, and business logic must be measured from the first foundation build.

Recommended rendering strategy:
- Cross-screen application UI: Flutter widgets plus theme.
- Lightweight 2.5D and game surfaces: CustomPainter (Canvas), layered cached paintings, animation controllers with explicit tickers.
- No full game engine is recommended. A package such as Flame must be justified before adding it; the current game mechanics are turn-based tap/sequence activities that do not require an engine update loop.
- Heavy scene reloads should be replaced by declarative screen composition with controlled lifecycle.

## 2. Module boundaries

### 1. Application shell and navigation
- `app_shell`: root scaffold, responsive layout shell, safe-area handling.
- `navigation`: route definitions, deep link support if later needed, modal stack, lifecycle-safe interruption.
- `settings_access`: sound, reset progress, storage inspection (optional), reset confirmation.

### 2. Reusable storybook UI
- Theme tokens, typography, color palette, elevated cards, shadows/lips, chips, ribbons.
- Bottom navigation, app bar pill, centered modal system, toast/notch-safe positioning.
- Minimum touch targets 48–58 logical pixels.
- Reduced-motion and accessibility support.

### 3. Story and vocabulary content repository
- Versioned JSON assets bundled in `assets/content/stories/`.
- `StoryRepository` loads and validates storyt data at startup.
- `StoryTextProcessor` provides one conversion pipeline:
  - `plain(raw)`
  - `segments(raw, vocabulary)`
  - `rich(raw, vocabulary)`
  - balanced annotation logic tested as unit tests
- No story markup logic scattered in UI widgets.

### 4. Educational activity engine
- Models:
  - `ActivityDefinition`
  - `ActivityType`
  - `ActivityResult`
  - `ActivitySession`
- Activity controller renders multiple-choice, ordering, sentence-meaning, detail, and inference inputs.
- Feedback modal after every answer.
- Validation uses exact structure from validated story data.

### 5. Game registry and game-session contracts
- `GameRegistry` constant IDs and metadata for all 8 games.
- `GameContent` deck generation exactly equivalent to the verified Godot implementation, including all authored/fallback logic.
- `GameSession` with:
  - immutable game ID, story ID
  - student ID captured at session start
  - correct/incorrect/hint tracking
  - per-skill metrics including attempts and correct
  - completion
  - elapsed time
- Games return one `GameResult` shape. No game-specific scoring.

### 6. Scoring, progression, and reward services
- `AttemptScorer`: `score = correct / total`, requires threshold check with epsilon `0.0001`.
- `ProgressionService`:
  - best score retention
  - attempt count
  - unlock rules
  - reward idempotency
- `RewardService`:
  - stars, coins, badges
  - `awardStory` only for new best and first completion
  - game badge only first completion
- `AnalyticsService`:
  - skill totals for activities + games
  - per-learner separately from pair/team data
  - support labels

### 7. Avatar customization and rendering
- Avatar model with:
  - gender
  - skin tone
  - hair style
  - hair color
  - outfit
  - accessory
  - customized flag
- Validation: valid option IDs and gender fallback.
- Renderer: layered, procedural CustomPainter; cache by combination key; allow animation ticker pauses.
- Pair and learner avatars must be independent.

### 8. Layered 2.5D environment rendering
- Static scenery caching:
  - cached `Picture` instances for scenery that does not change per frame
  - animation ticks limited to interactive/marker layers
  - single light/shadow direction equivalent to `LIGHT_DIR`.
- Stack:
  1. WorldBackdrop
  2. PageFrame border
  3. UI
- Performance profile cards:
  - map
  - story reader
  - activity feedback modal
  - all mini-games
- Parallax restrained; no unnecessary 3D.

### 9. Local persistence and versioned save schema
- Recommended: `flutter_secure_storage` is not needed (no cloud/profile authentication); use application documents directory plus versioned JSON.
- Storage service:
  - version 3 schema mapping
  - migrations represented as code modules, not scattered.
  - atomic write with temporary file, validation, backup rotation
  - primary + backup + crash-safe journal.
- Student isolation strictly from pair layer.

### 10. Offline content and asset management
- All content bundled as registered JSON assets.
- Asset manifest includes fonts and JSON.
- Licenses tracked in `docs/ASSET_CREDITS.md`.
- Optionally support obfuscation if needed, but not required.
- Only fonts are bundled non-code assets, matching the original license stance.

### 11. Diagnostics and automated testing
- Structured logging wrapper
- Debug panel optional (profile builds only)
- Unit tests for all pure Dart models
- Widget tests for responsive layouts at required sizes
- Integration tests for full READ -> ACTIVITIES -> GAME -> RESULT
- Golden tests for key screens (profile mode)
- Save corruption/restart tests.

## 3. Proposed technical decisions

| Concern | Decision |
|---|---|
| State management | Riverpod (or equivalent) with typed services. |
| Routing | `go_router` only if web/deep links needed; otherwise a constrained navigator plus route table. Avoid heavy web dependencies if mobile-only. |
| Persistence | JSON v3 + atomic writes; optional SQLite only if analytics growth proves JSON insufficient. |
| Validation | Strongly typed freezed/json_serializable or hand-rolled Dart models; no `dynamic` in persisted models. |
| Images | No bitmap story art initially; keep procedural canvas. |
| Fonts | Baloo2/Nunito under OFL, bundled. |
| Audio | Either synthesize with low-level PCM or bundle generated PCM cached from first launch. For simplicity, bundle original short loops after performance review. |
| Game rendering | CustomPainter and animation controllers. |

## 4. Critical separation

- UI widgets must not own educational rules.
- Reward and unlock services must not be called directly from game UI. Use GameResult receipt.
- Save service must not be directly scattered through widgets; use a unit-of-work/autosave timer.
- StoryDB loading in Flutter must sanitize once at load boundary.

## 5. Migration scope risks

- 8 game IDs and game content contract.
- BBCode/annotation behavior must be reimplemented and tested with the 48 documented cases, even if no external tests exist.
- All story placeholder gating.
- Save migration bridge issue (Godot `user://` vs Flutter storage).
- Two students on one device and name-based identity.
- Responsive rotation without losing in-flow state.

## 6. What is intentionally not proposed yet

- Exact UI package or theme package.
- Whether to use `flutter_hooks`.
- Whether to add custom native audio.
- Whether to support cloud backup (not required; offline-first only).
- Exact desktop resizing requirements.

All require later approval.
