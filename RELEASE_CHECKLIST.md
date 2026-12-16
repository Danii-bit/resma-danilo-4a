# Q-Tales (Flutter) — Release Checklist

Nothing here is done on the user's behalf: a release APK is only built after an
explicit go-ahead. This file is the exact list of what stands between the current
debug build and a shippable app.

## Already done

- [x] App identity: label "Q-Tales", portrait lock, backups disabled, no internet permission
- [x] Launcher icon generated procedurally for every density plus an adaptive icon (API 26+)
- [x] Launch screen uses the app's cream paper colour and the app mark
- [x] Release build type configured: R8 minification, resource shrinking, ProGuard rules
- [x] Offline content bundled (stories, two OFL fonts, synthesised music loop); no runtime downloads
- [x] Save validation, quarantine, rolling backup and recovery surfaced in the UI
- [x] Godot import adapter with preview + confirmation
- [x] Background music and sound effects, each with its own setting
- [x] Text size setting, screen-reader labels, reduced-motion support
- [x] Automated tests (see `flutter test`)
- [x] In-app Diagnostics for on-device measurement

## Size note for release measurement

Debug artifacts are not a size baseline: the current debug APK is ~184.7 MB
because debug builds embed unshrunk native code for every ABI, including the
audio plugin. The release configuration enables R8 and resource shrinking, so
the release APK must be measured fresh at release time - do not extrapolate
from the debug number.

## Release APK built for device testing (2026-10-21, authorised)

The client explicitly authorised a release-mode APK so the redesigned app can
be installed and tested on a physical phone.

| Item | Value |
|---|---|
| Path | `build\app\outputs\flutter-apk\app-release.apk` |
| Size | **53,626,007 bytes** (51.14 MiB) |
| Build mode | **release** - Dart AOT, R8 minification + resource shrinking, ProGuard rules applied |
| ABIs | arm64-v8a, armeabi-v7a, x86_64 (universal) |
| Package | `com.qtales.q_tales` 1.0.0 (1), minSdk 24, targetSdk 36 |
| Signing | **the Android debug certificate** - unchanged, because no release keystore has been supplied |
| Permissions | none beyond Flutter's own internal receiver permission - **no internet permission**, the app stays offline-first |

**This artifact is for the client's own device testing.** It is signed with the
debug key on purpose (the signing configuration was deliberately not changed),
so it must not be distributed or published. Item 1 below is still open.

## Blocking before a distributable release

1. **Release signing key**
   - Current `android/app/build.gradle.kts` signs release builds with the *debug* key.
   - Generate a real keystore, keep it out of git, and wire it via `key.properties`.
   - Command template:
     `keytool -genkey -v -keystore qtales-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias qtales`
2. **On-device QA (Phase 7)**
   - Install the profile/release build on a real Android phone.
   - Open Settings → Diagnostics, turn on the overlay, then walk the whole flow.
   - Record: startup ms, average build ms, average raster ms, worst frame ms, frames over 16.7 ms, and each transition time.
   - Repeat on a second, cheaper phone if available.
   - Compare like for like: same device, same build type, same screens.
3. **Acceptance thresholds** (provisional until real numbers exist)
   - No steady climb in build or raster time while reading or playing.
   - Worst frame under ~32 ms on the target device, excluding the first frame of a transition.
   - Startup under an agreed budget measured on the same device.
   - APK size at or below the Godot universal baseline (79,414,097 bytes) for a comparable universal build.
4. **Release build + measurement**
   - `flutter build apk --release --split-per-abi` for size per architecture.
   - `flutter build apk --release` for the universal artifact.
   - Record the **actual generated file size**, not an estimate.
   - Optional App Bundle (`.aab`) for Play distribution.
5. **Final content pass**
   - All eight sessions now carry the client's source content (`content_ready = true`). The only prototype content left is the extra practice story in slot 9. Confirm whether the practice story should ship.
6. **Accessibility pass**
   - Screen-reader labels on tappable vocabulary, cards and map markers: **done in
     code** (map markers announce story, lock state and best score; journey strip
     announces the current step; vocabulary chips announce word and meaning).
   - Text scaling: the in-app control is bounded (0.9x-1.3x) and multiplies with
     the system scale. Still to verify on a real device with the system font size
     at maximum.
   - Colour contrast of body text on cream cards still to be audited on screen.
7. **Documentation**
   - Update `ASSET_CREDITS.md` if any client artwork or fonts are added.
   - Record the final licence position for the shipped content.

## Explicitly not done, and why

- **No distributable release.** The APK above is debug-signed on purpose and is
  for the client's own device only. A keystore-signed build is still open.
- **AppDev_v2 has not been touched.** The reference project is read-only evidence.

---

## 2026-10-22 - release APK after the readability, data, audio and analytics round

| # | Item | State |
|---|---|---|
| 1 | Release keystore | **still open** - the build is signed with the debug key, for installing on the client's own phone only |
| 2 | `dart format --set-exit-if-changed lib test` | exit 0, 86 files |
| 3 | `flutter analyze` | no issues |
| 4 | `flutter test` | 163 tests, all passed |
| 5 | `flutter build apk --release` | built |
| 6 | APK path | `build/app/outputs/flutter-apk/app-release.apk` |
| 7 | APK size | 54,011,199 bytes (51.5 MB) |
| 8 | Build mode | release - AOT, R8 minification, resource shrinking |
| 9 | Package / version | `com.qtales.q_tales` 1.0.0 (1) |
| 10 | SDK | minSdk 24, targetSdk 36 |
| 11 | ABIs | arm64-v8a, armeabi-v7a, x86_64 |
| 12 | Permissions | no internet permission |
| 13 | Signing configuration | **unchanged** - `signingConfigs.getByName("debug")` |
| 14 | Bundled assets | 5 synthesised audio files, 8 stories, 2 OFL fonts and both licence texts |
| 15 | Dependencies added | none |
| 16 | AppDev_v2 | untouched - 0 files modified since 2026-10-17 |
| 17 | Device verification | **open** - the client must install it and send Settings -> Diagnostics |

---

## 2026-10-24 - eight-session flow, game fixes and verification round

| # | Item | State |
|---|---|---|
| 1 | Session content | **sessions 1–3 ready (verbatim client docs, 5/6/6 questions); sessions 4–8 registered `awaiting_source` with honest pending states** - see `planning/CONTENT_READINESS_REPORT.md` |
| 2 | Game playability | single check `StoryData.hasGameContent(gameId)` (legacy List rounds + new Map blocks) wired into the games hub and the activity host |
| 3 | Scoring | wrong answers counted once in seven games; word search counts one miss per wrong selection - verified wrong-then-right = 0.5 |
| 4 | `dart format lib test` | exit 0, 97 files |
| 5 | `flutter analyze` | no issues |
| 6 | `flutter test` | **196 tests, all passed** |
| 7 | New tests | `test/game_mechanics_test.dart` (6 mechanics tests on synthetic blocks), `test/session_flow_test.dart` (4 flow/pending tests), corrected `test/session_content_test.dart` |
| 8 | Content receipts | client source docs extracted verbatim to `review/source_content/Session_{1,2,3}.txt` + `review/session_flow_extracted.txt` |
| 9 | Distractor provenance | categorised in the readiness report; **22 app-written distractor strings (sessions 2–3) flagged for client review**; session 1 needs none |
| 10 | USB workflow | documented in `planning/USB_TESTING_GUIDE.md`; **no device was connected this round** (`adb devices` empty), so on-device verification stays open |
| 11 | Release keystore | **still open** - no release keystore supplied |
| 12 | New release APK | **not built this round** - code changed after the 2026-10-21/22 artifacts, so a fresh release APK must be cut before any new device testing; built only on explicit request |
| 13 | AppDev_v2 | untouched |
| 14 | Dependencies added | none |

