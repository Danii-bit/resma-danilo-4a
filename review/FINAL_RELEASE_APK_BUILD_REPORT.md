# FINAL_RELEASE_APK_BUILD_REPORT.md

## 1. Project root confirmation
- **Root (confirmed):** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`
- **Build source:** Current updated source in `AppDev_v3` (not `AppDev_v2`, not a previous APK)

## 2. Checkpoint
- **Pre-build checkpoint:** `review/checkpoints/PRODUCTION_APK_BUILD_START_20261107-114823.zip`
- Contains: `lib`, `assets`, `test`, `pubspec.yaml`, `pubspec.lock`, `android`

## 3. Pre-build inspection
- **Flutter/Dart:** Flutter 3.41.8 (stable), Dart 3.11.5
- **pubspec version:** `1.0.0+1`
- **Android config:** `android/app/build.gradle.kts` — `applicationId`/`namespace` `com.qtales.q_tales`, min/target/compile SDK from Flutter; release type configured with `isMinifyEnabled=true`, `isShrinkResources=true`, ProGuard rules.
- **Signing (as built):** Release build type uses `signingConfig = signingConfigs.getByName("debug")` (pre-existing config). **User explicitly authorized proceeding with debug signing for this pilot build; production signing credentials were not required/provided for this run.** No keystore passwords or secrets were printed or stored in source.
- **Assets/sessions:** Verified present via project structure; prior audits confirmed Sessions 1–8, games, map, Partner Mode, and Word Help assets present.

## 4. Commands executed
- `flutter --version`
- `flutter pub get` — completed (dependency constraints noted; no changes to lock beyond resolution)
- `flutter analyze` — **No issues found**
- `flutter test` — **All tests passed (262 tests, 0 failed)**
- `flutter build apk --release` — **completed successfully** (Gradle task `assembleRelease`, ~254.5s)

## 5. Flutter analysis and test results
| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | 262 passed, 0 failed |

## 6. Release build result
- **Command:** `flutter build apk --release`
- **Result:** **SUCCESS**
- **Output:** `√ Built build\app\outputs\flutter-apk\app-release.apk (52.5MB)` (Flutter reported)

## 7. APK verification (static inspection)
- **Path:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\build\app\outputs\flutter-apk\app-release.apk`
- **Exists / non-empty:** Yes
- **File size:** 55,098,799 bytes (52.55 MB)
- **Last modified:** 2026-11-07 13:04:32 (local)
- **Package (aapt2 badging):** `name='com.qtales.q_tales'`
- **Version:** `versionCode='1'`, `versionName='1.0.0'`
- **Target/compile:** `targetSdkVersion='36'`, `compileSdkVersion='36'`, `minSdkVersion='24'`
- **Application label:** `Q-Tales`
- **Valid Android package (aapt2 dump):** Yes (badging readable)

## 8. Signing status
- **Verified with:** `apksigner verify --print-certs` (Android build-tools 36.0.0)
- **Signer #1 certificate DN:** `C=US, O=Android, CN=Android Debug`
- **SHA-256:** `02770f3605d0293670224d69d7c101aa7402a847d65538aabe977db5dc544461`
- **SHA-1:** `30a5fc5e291967c62e8721675bb59826597165ad`
- **Status:** APK is **signed (debug certificate)**. This is **not a production release certificate**. Accepted only under explicit pilot authorization for this build; **not suitable for production distribution/update trust requirements without re-signing with the intended release key**.

## 9. Performance findings
- **Baseline:** `review/PILOT_PERFORMANCE_BASELINE.md` (Flutter Web profile harness; Android not measured)
- **Optimization report:** `review/PILOT_PERFORMANCE_OPTIMIZATION_REPORT.md`
- **Summary:** Prior harness measurements showed ~3.0s game launch and ~517ms interaction (includes waits/feedback windows; web only). No source optimizations applied—no confirmed safe bottleneck with measurable evidence; intentional feedback/animations preserved. **Android device performance remains NOT TESTED.**

## 10. Limitations and recommendations
- **Physical Android testing:** **NOT PERFORMED** (no install, no device).
- **Production signing:** This APK is **debug-signed** per authorization; establish and verify production signing before any production release.
- **Performance:** Validate on physical Android (profile/release) with DevTools for true latency, frame times, and memory.
- **Content:** 257 Word Help entries remain pending human Filipino/Cebuano validation (per prior reports).

## 11. Explicit confirmations
- No APK was installed on any device.
- No Android device was connected or controlled.
- No deployment, distribution, or upload was performed.
- No unrelated refactoring/redesign was performed.
- `AppDev_v2` was not accessed or modified.
- No production keystore passwords or sensitive signing data were exposed in this report.

## Final deliverable
- **Release APK (debug-signed, pilot-authorized):** `build\app\outputs\flutter-apk\app-release.apk`
- **Size:** 55,098,799 bytes (52.55 MB)
- **Application ID:** `com.qtales.q_tales`
- **Version:** 1.0.0 (1)
- **Mode:** Flutter release build (`--release`) with debug signing configuration as currently defined and explicitly authorized for this pilot build
