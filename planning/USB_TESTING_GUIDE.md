# USB Testing Guide — Q-Tales on a real Android phone

**Date:** 2026-10-24
**Purpose:** the exact, repeatable workflow for running Q-Tales on the client's
Android phone over USB so learner records, scoring, rewards and gameplay can be
tested on real hardware.

**Status honesty:** during this working session **no Android device was
connected** (`adb devices` listed an empty list; `flutter devices` showed only
Windows/Edge desktops). The paths in this guide stop at the tool level and the
final connect step must be done with a real phone. Nothing in this document is
a claimed device result.

---

## 0. What already holds in this environment (verified)

| Check | State |
|---|---|
| Flutter SDK | installed, `flutter doctor` passes earlier in this project |
| Android platform tools | `C:\Android\platform-tools\adb.exe` present;
  `adb devices` responds (currently "List of devices attached" with none) |
| Android SDK / Gradle | release APK was previously built
  (`build\app\outputs\flutter-apk\app-release.apk`, 51.14 MiB) |
| Debug APK | available for development instals |
| Internet permission | **none** — the app is offline-first; the phone needs no
  network connection for any of this |

## 1. One-time setup on the phone (client does this once)

1. **Settings → About phone** — tap *Build number* 7 times until
   "You are now a developer!" appears.
2. **Settings → System → Developer options** — enable:
   - *USB debugging* (yes to the prompt)
   - optionally *Stay awake* so the screen does not sleep while testing
3. Connect the phone to the PC with a **data-capable USB cable** (charging-only
   cables will not work).
4. When the phone asks **"Allow USB debugging?"**, tick *Always allow from this
   computer* and accept. If the dialog does not appear, re-plug the cable or
   switch the phone's USB mode from "File Transfer/Charge only" to
   "File transfer" so Windows engages the USB stack, then try again.
5. Windows may ask to install an MTP/ADB driver; the phone itself may show a
   notification whose mode selector must be set to *File transfer*.

## 2. Verify the phone is visible

```powershell
C:\Android\platform-tools\adb.exe devices
```

Expected when everything is right:

```
List of devices attached
R58Mxxxxxxx   device
```

- `unauthorized` → the "Allow USB debugging?" dialog is still unaccepted on the
  phone: accept it and rerun.
- empty → wrong cable/port/mode, or USB debugging is off; repeat step 1.

Then confirm Flutter sees it:

```powershell
flutter devices
```

The phone should be listed with its Android device id (the same string
`adb devices` shows).

## 3. Run the app on the phone (debug, hot reload)

From the project root (`AppDev_v3`):

```powershell
flutter run -d <device-id>
```

- `<device-id>` is the code from step 2 (e.g. `flutter run -d R58M1234567`).
- First run downloads Gradle dependencies then builds; later runs are faster.
- The app installs and launches on the phone.

**Hot reload vs restart while `flutter run` is attached:**

| Key (console) | Effect | Use for |
|---|---|---|
| `r` | **hot reload** — re-runs the Dart code, keeps app state (learner progress, current screen) | tweak colour/layout/text during review |
| `R` | **hot restart** — re-runs from scratch, app state resets | after changing app state/init logic, or when a screen misbehaves and you want a clean run |
| `q` | quits and keeps the app installed | end of session |

Note: content JSON (`assets/sessions/*.json`, `assets/stories/*`) is bundled at
build time — changing it needs a full rebuild, not just `r`.

## 4. Install-without-rebuild (testing a specific build)

The authorised release APK (debug-certificate signed, arm64/armv7/x86_64):

```powershell
C:\Android\platform-tools\adb.exe install -r "build\app\outputs\flutter-apk\app-release.apk"
```

`-r` reinstalls over the previous version. This APK must **not be distributed**
(unauthorised certificate); it is for the client's own phone testing only.

## 5. Reading logs while testing

```powershell
C:\Android\platform-tools\adb.exe logcat -s flutter
```

Stream Flutter logs while walking the flow; `Ctrl+C` stops. Crash stacks from
the app appear here too.

## 6. What to actually check on the phone (Phase 7 QA)

1. **Learner selection** → profiles stay separate; creating/switching learners
   persists across app restarts (force-close and relaunch).
2. **Adventure Map** → all eight session markers show; pan/readability on the
   physical aspect ratio.
3. **READ → ACTIVITIES → GAME → RESULT** for sessions 1–3:
   - story reader taps words for Word Help, Previous/Next work,
   - 5/6/6 EXPLORE questions each show exactly the promised count,
   - SIMULATE gives feedback and allows retry,
   - the session's own game (main idea board / word search / picture order)
     plays, scores, and reaching RESULT records progress;
   - **below 80 % does not advance to the next session; ≥ 80 % does.**
4. **Sessions 4–8 honest states:** marker shows "content pending"; opening the
   reader shows the awaiting-source note and Back — never fake paragraphs.
5. **Settings → Diagnostics** overlay on: record startup ms, average frame
   build ms, average raster ms, worst frame ms, frames over 16.7 ms and each
   screen transition time. Walk the same flow twice to compare.
6. **Pair (partner) session:** pair-level cooperative results must never
   appear in an individual learner's record — check Progress for the chosen
   learner afterwards.
7. **Rewards:** stars/coins/badges granted once per completion; restart-safe.

## 7. Troubleshooting quicklist

| Symptom | Fix |
|---|---|
| `adb devices` shows nothing | try the phone's USB-mode dropdown → *File transfer*; another cable/port; confirm USB debugging is enabled |
| `unauthorized` | re-accept the debugging prompt on the phone |
| `flutter run -d` cannot find device | set the exact id from `adb devices`; if multiple phones, `flutter devices` lists all ids |
| Install fails with `INSTALL_FAILED_VERSION_DOWNGRADE` | uninstall the older build first: `adb uninstall com.qtales.q_tales` |
| App icon appears but start-up fails | reproduce with `adb logcat -s flutter` during launch and report the stack |
