# Q-Tales Visual Consistency — Real Browser Capture Checklist
**Status:** Screenshots NOT captured/fabricated by the agent. Capture these from the actual running app (current source).
**Project:** `C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3`
**Output folder:** `review/q_tales_visual_consistency/`

## Run current source
```powershell
cd "C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3"
flutter run -d chrome
# or serve latest release build:
# flutter build web --release
# then serve build\web
```

## Required captures (real screenshots)
Save as PNG with clear names (suggested):
- `01_opening_screen.png` — opening with welcoming Q-Tales mascot
- `02_home_individual.png` — Home, Individual Mode, learner avatar(s)/mode/CTA visible
- `03_home_partner.png` — Home, Partner Mode
- `04_story_selection.png` / adventure map/library selection state
- `05_story_reading.png` — story reader page with illustration/text/Word Help entry
- `06_word_help.png` — Word Help panel showing English/Filipino/Cebuano sections
- `07_tasks.png` — TASKS/assessment question with answer choices
- `08_game_build_main_idea.png`
- `09_game_word_search.png`
- `10_game_picture_ordering.png`
- `11_game_word_hunt.png` — **letter grid with tracing path visible**
- `12_game_grow_word_garden.png`
- `13_game_sentence_builder.png`
- `14_game_barangay_mission_board.png`
- `15_game_story_treasure_quest.png`
- `16_mini_game_library.png`
- `17_result_screen.png` — result/congratulations with actual stats
- `18_adventure_map.png`
- `19_progress.png`
- `20_profile.png`
- `21_settings.png`

## What to verify while capturing
- Consistent Q-Tales palette (sky blue, light blue surfaces, leaf green, gold highlights, white/cream panels, dark navy text), rounded cards, readable typography (Baloo2/Nunito), consistent headers/buttons/nav.
- Home: mascot prominent in/near welcome panel, distinct from learner avatars; `Set Up Readers`/`Continue Adventure` visible.
- Word Hunt: responsive letter grid, continuous trace highlight (capture mid-trace if possible), question phase feedback, final result.
- Results: dynamic non-shaming messaging from actual performance; no fabricated stats.
- Responsive/no overflow at common widths (360/390/430) and desktop web.
- All functionality preserved (no APK claims, offline/local assets).

## Notes
- Do not fabricate screenshots. If a screen cannot be reached (locked/awaiting content), document the reason and capture the nearest available state.
- Mascot and learner avatars must remain visually/functionally distinct.
