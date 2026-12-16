# Opening Splash Storybook Redesign — Real Capture Checklist
**Status:** NOT captured/fabricated. Capture from the actual running Flutter Web app (latest `AppDev_v3` source/build).

## Run latest
```powershell
cd "C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3"
flutter run -d chrome   # or serve build\web (current release built)
```
Confirm: full illustrated storybook world, prominent Q-Tales branding, mascot integrated in world (no "reading guide" card), gold **Start Adventure** button.

## Required screenshots (save here)
1. `01_full_mobile_opening.png` — full mobile opening screen
2. `02_logo_branding_closeup.png` — logo and branding close-up
3. `03_landscape_village.png` — main landscape and village
4. `04_start_adventure_button.png` — Start Adventure button
5. `05_mascot_placement.png` — mascot placement in world
6. `06_configured_reader_state.png` — configured-reader state (if applicable; learner badge separate from mascot)
7. `07_desktop_responsive.png` — desktop responsive state

## States / checks
- **Unconfigured:** fresh profile/incognito or clear site data → `Start Adventure` opens reader setup.
- **Configured:** `Start Adventure` continues to adventure/story entry; learner avatar badge shows actual selected profile (not mascot).
- Check clipping, overlap, unreadable text, safe areas, reduced-motion behavior. No fabricated screenshots.