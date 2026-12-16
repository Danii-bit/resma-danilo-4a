# Phase 1A — Read-Only Source Inventory: Q-Tales AppDev_v2 (Godot)

Date of audit: 2026-10-15 (today's date per harness). Scope: documentation only; AppDev_v2 was not modified.

## 1. Reference project identity

- Project root: `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v2\readquest`
- Parent directory used for audit: same; no uncertain root was selected.
- Godot version: `4.7.2.stable.official.ed1daf0bf`
- Project configuration source: `project.godot`
- Config version: `5`
- Application name: `Q-Tales`
- Application description in `project.godot`: Q-Tales pair-based reading comprehension adventure for Grade 4.
- Main scene: `res://scenes/boot.tscn`
- Viewport base size: 390 x 844 (portrait), stretch mode `canvas_items`, aspect `expand`
- Handheld orientation setting in project.godot: `1` (portrait), while README documents sensor rotation through `screen_base.gd`
- Mobile renderer: `gl_compatibility` on both desktop and mobile
- Texture import: VRAM compression `import_etc2_astc=true`
- Script type: GDScript 2D / Control nodes
- Offline-first design: no internet permission in export presets; all assets bundled

## 2. Directory structure

Top-level `readquest` directories:

| Directory | Files | Notes |
|---|---:|---|
| `scenes/` | 24 `.tscn` | Screens and mini-games |
| `scripts/` | 59 `.gd` | ~20,952 GDScript lines across 59 files |
| `data/` | 8 JSON | Stories; only story 1 is complete |
| `assets/` | 4 files | 2 TTF variable fonts + import files |
| `themes/` | 1 `.tres` | Generated theme |
| `tools/` | 24 `.gd` + 24 `.tscn` | Smoke, nav, story text, student, game, UI walk, visual check, perf probe, QA audit |
| `docs/` | 46 files | Screenshots and `.gdignore` |
| `build/` | 89 files | APKs, IDsig, keystore, screenshots |
| `.godot/` | editor cache/import cache | Not audited line by line; existence only |

## 3. Autoloads / global state

| Autoload | Script | Role |
|---|---|---|
| `RQ` | `scripts/managers/readquest_core.gd` | PairData model, team progress, student registry, analytics, best-score logic |
| `SaveManager` | `scripts/managers/save_manager.gd` | JSON save/load, backup, debounced autosave |
| `StoryDB` | `scripts/data/story_db.gd` | Loads and validates all story JSON |
| `Rewards` | `scripts/managers/reward_system.gd` | Star, coin, and badge pool |
| `Sound` | `scripts/managers/sound_manager.gd` | Music and procedural SFX |
| `Router` | `scripts/managers/scene_router.gd` | All screen paths and fade transitions |
| `UI` | `scripts/ui/ui_theme.gd` | Palette, theme, widget factories, icon mapping |

## 4. Screen inventory

Top-level screens and hubs:

- `boot` -> application startup
- `home/welcome` -> Welcome
- `ui/how_to_play` -> How To Play
- `ui/settings` -> Settings
- `home/pair_setup` and `pair_setup/pair_confirm` -> Pair setup and confirmation
- `avatar/avatar_customizer` -> Avatar customization
- `map/adventure_map` -> Adventure Map
- `library/library_screen` -> Library hub
- `games/games_screen` -> Games hub
- `story/story_intro`, `story/story_reader`, `story/story_result` -> Story flow
- `activities/activity_host` -> Five activity types
- `games/*` (8 mini-games) -> Adventure games
- `progress/progress_screen` -> Per-learner progress
- `profile/profile_screen` -> Profile / identity

Mini-game scene set:

- `story_match`
- `reading_hunt`
- `word_quest`
- `build_story`
- `adventure_maze`
- `story_path`
- `clue_collector`
- `story_maker`

## 5. Educational data and content

- Stories live exclusively in `data/stories/*.json`.
- 8 story files; only story 1 (`story_01_whispering_river.json`) has full educational content.
- Stories 2–8 are placeholders: `content_ready=false`, one page, no vocabulary, no activities, no `game_content`.
- Story 1 has 4 pages, 11 vocabulary items, 5 activities, and `game_content` for all 8 mini-games.
- Required score is `0.8` for all 8 stories.
- Required activity types for story 1: `main_idea`, `detail`, `ordering`, `sentence_meaning`, `inference`.
- `StoryText` is the single content pipeline for markup cleanup, vocabulary highlighting, and BBCode balance. README documents a 48-check StoryText regression test.

## 6. Assets and dependencies

- Bundled non-font assets: none. All artwork, scenery, icons, avatars, map terrain, and reward visuals are procedural GDScript drawing (`draw_*`).
- Bundled fonts (SIL OFL 1.1):
  - `assets/fonts/Baloo2-Variable.ttf` (display)
  - `assets/fonts/Nunito-Variable.ttf` (body)
- Audio is generated at runtime by `music_kit.gd` / `sound_manager.gd`; no audio files are bundled.
- Third-party engine dependencies: Godot 4.7.2 itself only. No app-level external runtime dependency.
- Asset credits documented in `ASSET_CREDITS.md` and duplicated as top-level files `1`, `55` during earlier handling (same content).

## 7. Build artifacts

| Artifact | Path | Size (bytes) | Size (MiB) |
|---|---|---:|---:|
| Universal APK candidate | `build/Q-Tales-Client-Universal.apk` | 79,414,097 | 75.74 |
| Universal baseline APK | `build/Q-Tales-Client-Universal.BASELINE.apk` | 79,414,097 | 75.74 |
| Secondary universal APK | `build/Q-Tales-Universal.apk` | 79,389,326 | 75.72 |
| New universal APK variant | `build/Q-Tales-Client-Universal-New.apk.idsig` | 636,435 | 0.61 (IDSig-only) |
| ARM64-only APK | `build/Q-Tales-Client-ARM64.apk` | 27,664,925 | 26.38 |
| Older debug APKs | `build/old-debug-builds/*` | 58-87 MB | not current baseline |
| Project zip | `build/Readquest.zip` | 1,067,196 | 1.02 |

Additional build outputs:
- `build/shots/qa/390x844/` and `390x866/`: 30+ QA screen shots per size.
- `docs/screenshots/`: 45 screenshots.
- `build/qtales-clienttest.keystore`: test signing keystore.

## 8. Export / Android configuration

From `export_presets.cfg`:
- Two Android presets: `Android` (arm64-v8a only) and `AndroidUniversal` (armeabi-v7a + arm64-v8a + x86_64).
- Export mode: `all_resources`.
- Excludes `tools/*, docs/*, build/*, *.md`.
- No internet permission and no external storage permission.
- `user_data_backup/allow=false`.
- `screen/immersive_mode=true`; edge-to-edge false.
- Release keystore path points to `C:/qtales-keys/qtales-test.p12`.
- Gradle build not used (`use_gradle_build=false`).
- `compress_native_libraries=false`.
- Custom launcher icons are blank in presets (placeholder icons).

## 9. Shared logic vs Godot-specific implementation

Shared educational logic (port to Flutter as pure Dart models/services):
- Story schema and validation (`StoryDB`, `StoryText`)
- Activity records and answer mapping
- Scoring, pass threshold, best-score retention
- Reward idempotency
- Attempt counting
- Learner registry and analytics
- Game result model (`GameSession`, `GameContent`, `GameRegistry`)
- Save data contract (version 3)

Godot-specific implementation (reimplement, do not port 1:1):
- Scene tree routing and fade overlay
- Control node UI, styling, layout
- `_draw` procedural rendering
- GDScript signals and autoloads
- Godot save file APIs (`user://`)
- Resource loading and export packaging

## 10. Files inspected for this inventory

- `project.godot`
- `export_presets.cfg`
- `README.md`
- `ASSET_CREDITS.md`
- `scripts/managers/readquest_core.gd`
- `scripts/managers/save_manager.gd`
- `scripts/managers/scene_router.gd`
- `scripts/data/story_db.gd`
- `scripts/games/game_registry.gd`
- `scripts/games/game_content.gd`
- `scripts/games/game_session.gd`
- `data/stories/story_01_whispering_river.json`
- build artifact directory listing
- tools test harness source listings

No files were modified in AppDev_v2. No Godot process was launched against the project; only `godot --version` was used for the engine-version check.
