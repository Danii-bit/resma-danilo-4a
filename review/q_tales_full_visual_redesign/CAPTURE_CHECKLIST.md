# Q-Tales Full Visual Redesign — Real Browser Capture Checklist
**Status:** NOT captured/fabricated. Capture from the actual running app (current source in `AppDev_v3`).
**Folder:** `review/q_tales_full_visual_redesign/`

## Run
```powershell
cd "C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3"
flutter build web --release  # ensure current
flutter run -d chrome        # or serve build\web
```

## Opening screen — specific required evidence
- `opening_full_mobile.png` — full mobile viewport showing branding, mascot in welcome card, welcome message, CTA, adventure background, learner avatar area when applicable.
- `opening_welcome_panel_closeup.png` — central welcome panel close-up.
- `opening_mascot_visible.png` — mascot clearly visible beside/with the welcome message (Q-Tales mascot, **not** learner avatar).
- `opening_setup_readers_button.png` — `Set Up Readers` button (or `Continue Adventure` when configured) clearly visible.
- `opening_learner_avatar_separate.png` — learner avatar(s) shown separately from the Q-Tales mascot when configured.

## All required screens (real screenshots)
- Opening screen with visible Q-Tales mascot
- Reader setup
- Avatar selection
- Story selection
- Story reading
- Word Help
- TASKS
- Each of the 8 mini-games: Build the Main Idea, Word Search, Picture Ordering, Word Hunt (letter grid + tracing), Grow the Word Garden, Sentence Builder, Barangay Mission Board, Story Treasure Quest
- Mini-Game Library
- Result/Congratulations
- Adventure Map
- Progress
- Profile
- Settings

## Verification notes (record honestly)
- Mascot is permanent Q-Tales character; learner avatar is separate profile character.
- All functionality preserved (8 sessions, content, mechanics, single-attempt, scoring, 80% threshold, locks, Practice/Partner isolation, offline).
- No fabricated screenshots. If blocked (locked content/state), document reason.