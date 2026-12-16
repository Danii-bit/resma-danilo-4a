# FINAL PILOT APK BUILD REPORT (Verified Rebuild)
**Date:** 2026-11-08 (local workspace build)  
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` (AppDev_v2 not accessed/modified)  
**Purpose:** New pilot-ready release APK containing latest verified TASKS answer-validation fixes. **Not** a production-signed release.

## 1. Required fixes confirmed in source (not reverted)
Verified present in `lib/screens/activity_host_screen.dart` (shared TASKS match handler):
1. **Learner-selected answer feedback:** wrong tap shows the learner’s selection as incorrect; correct option revealed only as feedback (never substituted for the learner’s selection).
2. **Incorrect answers retryable:** wrong match pairs remain enabled for retry; correct pairs lock.
3. **Correct answer revealed only as feedback:** no auto-selection/acceptance of correct answer on wrong tap.
4. **Completed match `ResultAttempt`:** exactly one `ResultAttempt(correct:true)` added when all pairs are matched (`allRight`).
5. **`_argsLoaded` guard:** `didChangeDependencies` initializes route args once, preventing dependency reloads from overwriting in-progress `results`.
6. **Completion/progression:** match completion advances (`_nextActivity`); end-of-TASKS flows to GAME/`recordAttempt` as designed.
7. **80% progression threshold unchanged:** session `required_score` 0.8 preserved; `recordAttempt`/progression logic not modified to lower threshold.

Evidence: `review/CRITICAL_TASK_ANSWER_VALIDATION_REPORT.md`, regression tests `test/tasks_match_answer_validation_test.dart`, `test/tasks_match_all_sessions_test.dart` (7/7 match activities, S1,4,5,6,7 actual JSON), `test/tasks_sessions_238_verification_test.dart`.

## 2. Pre-build checkpoint and verification
- **Filesystem checkpoint (before build):** `review/checkpoints/PRE_PILOT_APK_REBUILD_20261108-202022.zip` (1,759,686 bytes).

| Step | Command | Result |
|---|---|---|
| Dependencies | `flutter pub get` | Succeeded |
| Static analysis | `flutter analyze` | **No issues found** |
| Tests | `flutter test` | **290 passed, 0 failed** |

**Test count note:** increased from 279 to **290** (+11) due to added pre-APK verification tests: `tasks_match_all_sessions_test.dart` (7) and `tasks_sessions_238_verification_test.dart` (4). No tests weakened or removed.

## 3. APK build (executed)
- **Command:** `flutter build apk --release` (actually executed)
- **Build window:** started 2026-11-08 20:22:32 local; completed 2026-11-08 20:29:45 local (Gradle ~409.4s)
- **Mode:** Flutter **release**
- **Signing:** existing **debug signing** key (previously authorized pilot configuration). **No production keystore. No debug-mode APK.**

## 4. APK artifact & verification
| Field | Value |
|---|---|
| Expected output | `build/app/outputs/flutter-apk/app-release.apk` |
| Exists | **Yes** |
| Full path | `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\build\app\outputs\flutter-apk\app-release.apk` |
| File size | **55,098,799 bytes** (52.55 MB) |
| Last write time (local) | **2026-11-08 20:29:36** (new build; supersedes 2026-11-07 13:33:09 pilot build) |
| Application ID | `com.qtales.q_tales` (`aapt dump badging`) |
| Version | `versionName='1.0.0' versionCode='1'` |
| Integrity/signature | `apksigner verify --verbose --print-certs`: **Verifies**; v2 APK Signature Scheme verified; 1 signer |
| Signer | `CN=Android Debug, O=Android, C=US` |
| Certificate SHA-256 | `02770f3605d0293670224d69d7c101aa7402a847d65538aabe977db5dc544461` (**matches previously authorized pilot signing identity**) |

## 5. What changed since the previous pilot APK (2026-11-07)
- TASKS **match** answer handling fixed (shared): learner’s wrong selection shown/recorded correctly, retry enabled, no correct-answer substitution, progression unblocked.
- Completed match activities produce exactly one `ResultAttempt` for task scoring/progression.
- `ActivityHostScreen` arg reload guarded (`_argsLoaded`) to preserve in-progress results.
- Additional regression/verification tests added; full suite **290 passed**, analyze clean.

## 6. Remaining limitations (honest)
- **Android/Partner Mode on-device testing not performed or claimed.** No APK installed, no device connected.
- Pilot build uses **debug signing** — suitable for pilot/internal testing only, **not** production/Play distribution.
- Visual confirmation of the reported Android TASKS UI states was not reproduced on a physical device in this environment; fix verified by source tracing + widget interaction tests with real session data.
- No APK published, distributed, or uploaded externally.

## 7. Success condition
A new, verified release-mode pilot APK exists at:  
`build/app/outputs/flutter-apk/app-release.apk`  
Built from the latest source containing all verified TASKS fixes (including `_argsLoaded`), with `flutter analyze` clean and **290/290 tests passing**.