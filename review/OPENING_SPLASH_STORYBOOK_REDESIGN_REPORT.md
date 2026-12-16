# Opening Splash Storybook Redesign Report
**Date:** 2026-11-09  
**Project (ONLY):** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3` (`AppDev_v2` never accessed)  
**No APK generated. No physical Android testing claimed.**

## 1. Files modified
- `lib/screens/welcome_screen.dart` — **fundamentally redesigned** from a white welcome-card composition to a full-bleed illustrated storybook adventure splash (game title screen). Preserves all navigation/reader logic.
- `test/hub_screens_test.dart` — minimal: CTA finder updated to `Start Adventure` (navigation assertion unchanged).
- `test/visual_round_test.dart` — minimal: splash open test uses `Start Adventure`, disables animations for `pumpAndSettle` (new ambient clouds respect reduced motion); behavioral assertions preserved.
- `test/play_mode_test.dart` — minimal: welcome-screen solo-reader test now verifies `Start Adventure` + `Ana` present / `Ben` absent (core behavior preserved); obsolete `Individual Mode` label removed because splash no longer shows mode chip text.
- Reports/checkpoints created under `review/` (this report, `review/opening_splash_redesign/`).

**Not modified (preserved):** reader setup flow, avatar selection, learner profiles/records, Partner/Individual Mode logic, story/session/game/result/progress screens, scoring, progression, offline behavior. `lib/ui/opening_sequence.dart` retained; `lib/ui/q_tales_mascot.dart` reused.

## 2. New landscape composition
`_StorybookWorldPainter` (original `CustomPainter`, local/offline) renders a layered illustrated world filling the display:
- Bright blue sky gradient.
- Warm sun with glow.
- Soft white clouds with gentle drift (respects reduced motion).
- Distant green mountains and far hills.
- Lush green ground.
- Flowing river/stream with highlight.
- Recognizable golden adventure path leading into the environment.
- Charming village with colorful houses.
- Tropical palm trees, trees, flowers, and foreground grass tufts.

The environment is the primary visual element; **no large white card covers the landscape**.

## 3. Logo and branding improvements
- Prominent **Q-Tales** wordmark at top (Baloo 2, large responsive size) with soft glow/shadow for readability over the landscape.
- Original **book emblem** (gold rounded badge with book icon).
- **`Read • Explore • Understand`** tagline in a subtle pill beneath branding.
- Branding remains readable against the illustrated background.

## 4. Mascot placement
- **Removed** the “Hi, I’m your reading guide!” narrator presentation and card-based guide layout.
- Reused the original Q-Tales mascot (`QTalesMascot`) as an **adventure companion integrated into the world** (positioned near the landscape/path area, with ground shadow). It does not introduce itself as a reading guide and does not obscure logo/background/CTA.
- **Distinct from learner avatar:** learner’s selected avatar remains actual profile data and is shown separately as a small profile badge when configured.

## 5. Start Adventure navigation behavior (preserved)
Single prominent gold **`Start Adventure`** button (book/adventure icon, rounded/dimensional, comfortable touch target, lightweight press feedback, reduced-motion compatible).
- **No readers configured (`!state.pairReady`)** → `Navigator.pushNamed(context, '/pair')` (existing reader setup flow).
- **Readers configured (`state.pairReady`)** → `Navigator.pushNamed(context, '/stories')` (existing adventure/story entry point).
No new setup flow. Individual/Partner Mode and learner records preserved.

## 6. Assets and licenses
- **No new external image packs integrated** (Kenney/OpenGameArt not downloaded in this pass; per-asset license verification required before integration). See `review/QTALES_VISUAL_ASSET_INVENTORY.md`.
- **Used:** existing bundled Baloo 2/Nunito (OFL), Material Icons (Flutter SDK), existing original `QTalesMascot` (project code art, `assets/mascot/README.md`), and **new original CustomPainter landscape** in `welcome_screen.dart` (local/offline). No copyrighted/unlicensed/watermarked/paid/remote-runtime artwork.

## 7. Animation behavior
- Subtle cloud drift via a single ambient controller (slow, lightweight). **Respects reduced motion** (`MediaQuery.disableAnimations` stops motion and shows a calm static phase).
- Mascot uses existing lightweight/reduced-motion-aware behavior.
- Start button has press-scale feedback; navigation not delayed.

## 8. Responsive findings
- `LayoutBuilder`/`SafeArea`/`Stack` positioning adapts to compact/narrow/tall sizes; branding/button/mascot scale responsively.
- Button text made `Flexible` with ellipsis to prevent overflow; `flutter analyze` clean.
- **Manual QA needed:** verify mascot/profile badge do not overlap CTA on very small/narrow viewports and with large text scaling; check landscape focal points at 360×800, 390×844, 412×915, 430×932, and desktop.

## 9. Actual browser screenshots
**Not captured/fabricated (environment limitation).** Required real screenshots checklist: `review/opening_splash_redesign/CAPTURE_CHECKLIST.md` (create/use if needed) and `review/q_tales_full_visual_redesign/CAPTURE_CHECKLIST.md`. Save real captures under `review/opening_splash_redesign/`:
1. Full mobile opening screen
2. Logo and branding close-up
3. Main landscape and village
4. Start Adventure button
5. Mascot placement
6. Configured-reader state (if applicable)
7. Desktop responsive state

**Run latest source:**
```powershell
cd "C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3"
flutter build web --release   # already built
flutter run -d chrome         # or serve build\web
```
Use fresh profile/incognito or clear site data to capture unconfigured state.

## 10. Flutter analysis and test results
```text
flutter analyze               → No issues found
flutter test                  → 320 passed, 0 failed
flutter build web --release   → √ Built build\web
```
Existing tests not weakened/removed; only minimal, justified adaptations for the intentional splash redesign (CTA label `Start Adventure`; obsolete welcome-card mode label removed where UI no longer shows it; reduced-motion in splash-open test for continuous ambient animation).

## 11. Remaining limitations
- **No real browser screenshots/visual acceptance evidence** yet (manual capture required).
- The landscape is original CustomPainter art; if a cohesive licensed Kenney/OpenGameArt set is later selected, integrate only with per-asset license/attribution/local bundling and regression checks.
- Verify mascot/learner-badge/CTA spacing on very narrow screens and large accessibility text.
- The user’s second reference image was referenced in the request; implement/adjust further against actual captured screenshots or an attached reference as needed.

## Checkpoint
- `review/checkpoints/PRE_SPLASH_REDESIGN_20261109-133922.zip` (pre-redesign `welcome_screen.dart`, `opening_sequence.dart`, `q_tales_mascot.dart`)
