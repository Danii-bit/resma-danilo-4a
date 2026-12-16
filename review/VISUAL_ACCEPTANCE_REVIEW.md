# Visual Acceptance Review - Q-Tales (Flutter migration)

**Date:** 2026-10-18
**App under review:** AppDev_v3 (Flutter) - the real build served from build/web in a real browser (headless Chrome via the DevTools Protocol)
**Evidence:** AppDev_v3/review/screenshots/ - 57 PNG screenshots from the acceptance pass (49 from the acceptance pass; 8 post-implementation captures b1-b7 + b2b, see section 11) plus the avatar round a01-a09 (see section 12)
**Design reference:** review/reference/design_reference.jfif - supplied 2026-10-18; evaluation in section 3
**Application source modified during this review:** none during the acceptance pass - the review itself was read-only. Afterwards, on your instruction, Option B was implemented in AppDev_v3 (2026-10-18) and the affected screens were re-captured - see section 11.

**Verdict:** PASS with polish items. The full journey was exercised end-to-end on phone and tablet with real screenshots; no blocking visual or functional defects were found in the reviewed scope. The items in section 7 are polish / reporting-semantics issues, not blockers. **Update 2026-10-18:** Option B (word help for every word + pronunciation) was chosen and implemented, with fresh evidence (section 11); P2-5 is resolved. Release readiness still awaits: (a) your approval of any P1 items to implement next; (b) an on-device pass (audio, real-touch swipe, performance); (c) explicit release authorization plus the release-keystore decision.

---

## 1. How this review was performed

- The real app build was served locally (port 8098) and driven with headless Chrome through the DevTools Protocol; a single scripted journey executed the whole app for real: pair setup, avatar customisation, map, reader, all five activities, Story Match and Build The Story, exit paths, result, rewards, progress, profile, settings, diagnostics, the library and the How to Play screen.
- **Phone:** 390x844 CSS px at 2x (screenshots 780x1688). **Tablet:** 800x1280 CSS px at 1.5x (screenshots 1200x1920).
- Taps were located through Flutter's **accessibility semantics tree** (node labels and rectangles - the same tree screen readers consume), with coordinate fallbacks. This is also indirect evidence that the semantics layer is rich and correctly labelled.
- A **true-reload persistence test** was added: the page was re-navigated with a cache-busting URL (a hash-only navigation does not reload a Flutter web app) to prove save/restore across a real relaunch.
- Every screenshot in the evidence folder is a frame captured from this running app. No mockups, no re-drawn frames, no fabricated states.

## 2. Screen inventory and evidence (review tasks 1 and 2)

Status legend: **Full** = complete and working for the story-1 content; **(polish)** = works, with a minor listed issue; **Placeholder** = deliberately stubbed content.

| # | Screen / feature | Status | Evidence | First-hand observations |
|---|------------------|--------|----------|-------------------------|
| 1 | Welcome | Full | 01_welcome.png; state_check_welcome.png | Title, subtitle, pair avatars once paired, Start Pair Setup / Continue Adventure, Progress and Games links |
| 2 | Pair setup | Full | 02_pair_setup.png; 03_pair_filled.png | Two reader cards, name fields, gender choice, Customize Avatars |
| 3 | Avatar customisation | Full | 04a_avatar_reader1_default.png; 04b_avatar_reader1_styled.png; 05_avatar_reader2.png | Live preview, option chips with ticks, summary line, per-reader flow, Finish Setup |
| 4 | Adventure map (home) | Full | 06_map.png; 25_map_after_win.png; 32_map_with_overlay.png | Eight story markers with padlocks, pair at story 1, "Next up" card with Go, bottom nav |
| 5 | Story intro (selection detail) | Full | 07_story_intro.png | Title, place, description, placeholder banner, game preview, Start Reading |
| 6 | Story reader | Full (polish) | 08_reader_page1.png; 11_reader_page4.png; 36_tablet_reader.png; b1 (current) | Journey strip, illustration, "Page x of 4" + bar, tip line, every word tappable with no highlight styling (since the Option B round - b1, b6, b7), word chips, Previous/Next, Take Activities |
| 7 | Word help modal | Full | 09_vocab_dialog.png (before); b2 ("the"), b2b ("water"), b3 ("whispering") | Word, meaning, example for key words, "Hear it" pronunciation button, Got it; reader dimmed behind |
| 8 | Word list sheet | Full | 10_word_list.png; b4 (current copy) | Key words with meanings; copy now says "hear it" |
| 9 | Challenge 1: main idea | Full | 12_activity_main_idea.png; 13_activity_correct_dialog.png | Question, three choices, hint, correct-answer dialog |
| 10 | Challenge 2: detail | Full | 14_activity_detail.png | Question, choices, hint |
| 11 | Challenge 3: ordering | Full (polish) | 15_activity_order.png; 16_activity_order_filled.png | Tap-to-order events, Check Order disabled until filled |
| 12 | Challenge 4: sentence meaning | Full | 17_activity_sentence.png | Sentence card and meaning choices |
| 13 | Challenge 5: inference ("detective") | Full | 18_activity_detective.png | Question, choices, hint |
| 14 | Games hub | Full | 26_games_hub.png; 26b_games_hub_challenges.png | Eight game tiles plus the reading-challenges section |
| 15 | Game: Story Match | Full | 19_game_story_match.png; 19b_game_feedback.png; 20_game_leave_dialog.png; 21_game_finished_card.png | Rounds, mismatch feedback dialog, leave confirmation, finished card with practice-only note |
| 16 | Game: Build The Story | Full | 27_game_build_story.png; 27b_game_build_story_tapped.png | Word tiles, tap to build |
| 17 | Other six games | Implemented; not exercised this session | hub tiles only | Reading Hunt, Word Quest, Adventure Maze, Story Path, Clue Collector, Story Maker |
| 18 | Result and rewards | Full (polish) | 22_result_top.png; 23_result_stats.png; 24_result_more.png | Celebration + confetti, 100% attempt, best score, "Required to pass 80%", stars/coins, "Next location unlocked" |
| 19 | Map after a win | Full | 25_map_after_win.png | Gold star cluster at story 1; story 2 unlocked with a glow |
| 20 | Progress dashboard | Full (issue P1-1) | 28_progress.png; 28b_progress_scrolled.png | Learner header, stat rows, per-story bests and attempts |
| 21 | Library | Full | 37_library.png; 37b_library_lower.png | Filter chips, thumbnails, ready/locked/pending states |
| 22 | Profile | Full | 29_profile.png | Learner cards with editor, active-learner selection, Settings entry |
| 23 | Settings | Full | 30_settings.png; 30b_settings_xl.png; 30c_settings_lower.png | Music/SFX, text size with live preview (XL verified), data, import, diagnostics, reset |
| 24 | Diagnostics | Full | 31_diagnostics.png; 31b_diagnostics_overlay_on.png; 32_map_with_overlay.png | Teacher card, frame overlay toggle, real measurements |
| 25 | How to Play | Full | 38_how_to_play.png; b5 (current copy) | Journey explanation (read / answer / play / result), offline note; the "Read" line now matches the tappable-word behaviour |
| 26 | Tablet pass | Full (polish) | 33_tablet_welcome.png; 34_tablet_map.png; 35_tablet_story2_placeholder_intro.png; 36_tablet_reader.png | Welcome and map fine; reader composition notes in P1-3; story 2 handled as a placeholder |
| 27 | Save and restore | Verified | state_check_welcome.png; state_check_map.png | After a true page reload the save restored the pair, the avatars and the map |

Required-capture checklist (task 2 wording): welcome (01), home/map (06), avatar (04a/04b/05), story selection (07), reading (08/11/36), vocabulary modal (09), ordering (15/16), sentence work (17 plus Build The Story 27/27b), comprehension (12/13), game selection (19/26), results/rewards (22/23/24), profile and settings (29/30). Full index in Appendix A.

## 3. Task 3 - design reference evaluation (completed 2026-10-18)

**Reference:** one mockup board supplied by the user - 16 phone screens in a single image, saved at review/reference/design_reference.jfif (896 x 1195). It shows the original Q-Tales design vision: a bright yellow/green palette, painted illustrations, a boy mascot ("Happy Reading!"), Quezon-themed stories ("Home Sweet Home in Quezon", "Quezon Integrated School", "Quezon Stories") and a Word Help modal with English/Filipino/Cebuano meanings and pronunciation playback.

**Screen-by-screen alignment**

| Reference screen | App equivalent | Alignment | Notes |
|---|---|---|---|
| 1. Splash: logo, "Read - Explore - Understand", village scene, yellow Start | Welcome (01_welcome) | Partial | App has a text title on a procedural hills/river scene; no logo art, no tagline; button is teal, not yellow |
| 2. Choose a Story Category (Home / School / Community cards) | Adventure map (06_map) + Library (37) | Different approach | App organises stories as one 8-location journey; Library lists all stories without category tabs |
| 3. Choose Your Avatar (12 faces, name, Individual / Partner / Group) | Pair setup + avatar customisation (02-05) | Evolved, one gap | App customiser is deeper (per-reader skin/hair/colour/outfit/accessory) but has no mode picker - it is pair-first |
| 4. Story chapter list (5 rows, "Home Sweet Home in Quezon") | Story intro (07) + map markers | Different approach | Per-story intro + journey map replaces the chapter-list home; the story set is also different (see content note below) |
| 5. Reader: illustration, text, Word Help button, Previous/Next | Reader (08, 11, 36; b1, b6, b7) | Strong match, evolved | Every word tappable with a meaning (no underline; b1), word list sheet, page progress bar, journey strip, Take Activities CTA |
| 6. Word Help modal: pronunciation, English/Filipino/Cebuano, Play Pronunciation | Word help modal (09; b2, b3) | Closed for English + pronunciation (2026-10-18) | App shows word + English meaning (+ example for key words) + "Hear it" pronunciation button; Filipino/Cebuano meanings still to come from client-supplied translations |
| 7. Put It In Order (events, 4 picture tiles, Check) | Ordering challenge (15, 16) | Different approach | Text rows (3 events) instead of picture tiles; same tap-in-order interaction and Check button |
| 8. Put It in Order (sentence), word tiles to numbered slots | Build The Story game (27, 27b) | Same concept | Shipped as a mini-game; the app variant is richer |
| 9. Quezon Stories list | Library (37, 37b) | Partial | App filters by progress (Ready / Content pending / Completed) instead of story category |
| 10. Detail Hunt (find details, including picture counting) | Detail challenge (14) + Reading Hunt game | Different interaction | App detail check is a single choice question; the reference is a multi-item hunt list |
| 11. Reading Detective: paragraph, main-idea question, A-D options | Main idea (12) + detective (18) | Strong match | App uses large option buttons (no A-D badges); instant feedback instead of a Check button |
| 12. Make a Sentence | Build The Story (same as 8) | Same concept | - |
| 13. Profile: avatar + name, mode, change avatar/name/mode, log out | Profile (29) | Strong match, evolved | Learner cards + active-learner switch; no mode row and no Log Out (no accounts - local profiles instead) |
| 14. Library with category tabs and search | Library (37, 37b) | Partial | See 9; no search was visible in the captured screen |
| 15. Games: 4 cards (Put It In Order, Reading Detective, Detail Hunt, Word Match) | Games hub (26, 26b) | Strong match, expanded | App has 8 games plus the reading-challenges section; the reference's four map onto app activities/games |
| 16. Settings: Language, Audio, Font Size, Help & Guide, About, Log Out | Settings (30) + How to Play (38) | Partial | Font size and audio match (app adds an SFX toggle, Data, Import, Diagnostics, Reset; Help exists as How to Play); missing Language selector and About; Log Out not applicable |

**Visual language comparison**

- Palette: the reference uses a bright yellow primary with green and red accents and saturated illustrations; the app uses a deep-teal primary with gold rewards and cream/soft-green storybook scenery. Same friendly tone, different accent choice.
- Typography: both use rounded, friendly typefaces; the app ships Baloo 2 and Nunito, which read close to the reference style.
- Buttons: the reference uses yellow pills with dark text; the app uses teal rounded buttons with white text plus outlined secondary buttons.
- Illustration and characters: the reference is painted (village scenes, houses, faces, boy mascot); the app is flat procedural vector art with no mascot.
- Navigation: the reference bottom nav varies (Home/Profile/Settings on the category screen; Home/Library/Games/Profile elsewhere); the app uses Map/Games/Progress/Profile with the Library in the map's top bar (Progress is an app addition).

**Reference features not present in the app.** Note: a search of both projects shows no Filipino/Cebuano/Tagalog or pronunciation data in the Flutter app or the old Godot app - these were original-vision features that were never implemented, so they are not migration regressions:
1. Multilingual word help (English/Filipino/Cebuano) and per-word pronunciation playback - the largest functional gap. **Update 2026-10-18:** per-word pronunciation is now implemented (device TTS, "Hear it") and English meanings exist for every word in story 1; Filipino/Cebuano meanings still need client-supplied translations.
2. UI language setting.
3. Mode picker (Individual / Partner / Group) - the app implements the Partner concept only.
4. Story categories (Home / School / Community).
5. Mascot art and the "Happy Reading!" touch.
6. Picture-based activity tiles (the app presents activities as text only).
7. About screen (Help exists as How to Play; About does not).

**Content note:** the reference's stories are Quezon-themed and different from the app's current eight-story set (story 1 fully authored, 2-8 placeholders). Matching the reference's story content is a content-production question, not a visual fix.

**Where the app goes beyond the reference (recommended to keep):** pair sessions with learner separation and active-learner switching; five-family avatar customiser with persistence; eight mini-games; stars/coins/badges and map rewards; progress dashboard with per-skill stats; the journey strip with the 80% pass rule and best-score retention; offline-first save with backup/quarantine, Godot-save import and diagnostics; text scaling and reduced-motion accessibility.

**Alignment options (proposal at review time; Option B chosen and implemented 2026-10-18 - see section 11)**

- **Option A - cosmetic alignment (low risk):** add the "Read - Explore - Understand" tagline to the Welcome screen; make main action buttons golden-yellow with dark text (Start, Continue, Check, Next) while keeping teal for secondary surfaces and headings; add A-D letter badges to challenge options; echo the reference's tip line in the word-help modal ("Tap any word you don't understand...").
- **Option B - content and audio (needs data and decisions):** multilingual word entries for the story word lists (translations must be supplied or approved - they cannot be invented); per-word pronunciation playback ("Play Pronunciation") would need recorded audio assets or a TTS dependency - a product decision, since the app currently ships no audio files and runs fully offline.
- **Option C - product structure questions:** Individual/Group modes, story categories, UI language selector. Recommendation: keep the evolved journey-map structure and pair model unless the client explicitly wants the original structure.

**Recommended at review time:** implement Option A, take the Option B content decisions to the client, and decline Option C for now.

**Decision (2026-10-18):** you chose **Option B**, with the scope refined in your words: every word in the story (including simple words like "is"/"the") gets a meaning and a simple definition, plus short audio pronunciation - and the highlight styling on story words was removed, since every word is now tappable. Multilingual (Filipino/Cebuano) meanings were not part of this instruction and remain open - they still need client-supplied translations and cannot be invented. Implementation and evidence: section 11. The remaining Option A cosmetics and Option C were left untouched.

## 4. Task 4 - avatar verification

Method: exercised through the real UI with real taps; evidence 04a, 04b, 05, plus the save file and the post-reload welcome.

- **Rendered combinations sampled:** skins s3 and s4; hairstyles short, braids, spiky; hair colours h2 and h3; outfits c1, c2 and c5; accessories none, cap and star pin - across both readers.
- **Layering and quality:** all sampled combinations rendered cleanly, with no clipping or conflicting parts (the cap sits over the spiky hairstyle; the star pin stays visible with braids). Flat, consistent art style.
- **Summary line** shows gender, skin, hairstyle, outfit, accessory (for example "boy - s4 - braids - c5 - star_pin" in 04b) but **not hair colour**, although colour is selectable. Worth confirming as intentional (see P2-3).
- **Persistence:** the save stores the full avatar objects; after a true reload the welcome showed both customised avatars (state_check_welcome.png).
- **Coverage:** the combination matrix was sampled, not brute-forced, in this pass; no combination appeared gated or invalid, and every option chip exercised produced a visible change.

## 5. Task 5 - animation and interaction inventory

**Implemented and verified in this review**

| Item | Where | Evidence |
|------|-------|----------|
| Map ambient animation (ticking timer, about 83 ms per frame) | lib/ui/adventure_map_view.dart:55 | Story-2 unlock glow visible in 25_map_after_win vs 06_map; campfire/river scenery on the live map |
| Reader page transition (AnimatedSwitcher, 220 ms fade + slide) | lib/screens/story_reader_screen.dart:201-206 | Page turns between 08 and 11; reduced-motion path sets duration to zero (line 202) |
| Reward celebration (AnimationController, 1500 ms) | lib/ui/reward_hero.dart:18 | Confetti and hero captured mid-animation in 22, 23, 24 |
| Dialog transitions (Great Job, Not that one, Leave, vocabulary) | Material defaults | Captured as stills 13, 19b, 20, 09 |
| Selection states (chips, segmented controls, journey strip) | Various | Visible across 04b, 05, 12, 19, 30b |

**Implemented and verified by automated test (motion itself not captured)**

| Item | Where | Evidence |
|------|-------|----------|
| Swipe-to-turn in the reader (onHorizontalDragEnd, threshold +/-60) | lib/screens/story_reader_screen.dart:196-199 | test/accessibility_test.dart:164 flings the card and asserts progress 0.25 -> 0.5. Automated CDP drags (mouse with buttons, touch events, gesture synthesis) did not trigger it in headless Chrome - automation limitation; one manual device check recommended |

**Implemented, not verifiable in this setup**

- Synthesized background music and SFX (audioplayers) - headless browsers cannot be listened to; needs a device listen.
- Full reduced-motion behaviour end-to-end - the code path is confirmed; it was not toggled during the review.
- Button ripples and scroll physics - Material defaults, not captured as motion.

**Planned only:** none found for story-1 content; stories 2-8 are content placeholders by design.

## 6. Persistence and save-restore (verified)

- Procedure: full journey with names (Maya/Leo), waited for the debounced save, then re-navigated with a cache-busting URL (a true reload) - the welcome offered "Continue Adventure" with both customised avatars, and Continue opened the map in the saved state (state_check_welcome.png, state_check_map.png).
- Save payload (version 3) lives in localStorage as flutter.qtales_save.raw and includes players, avatars, pair_ready, team progress, rewards, settings and student records.
- One earlier anomaly explained (not a bug): finishing pair setup with empty name fields keeps pair_ready=false by design - isPairConfigured() requires both names plus customised avatars (lib/state/learning_state.dart:194-199) - so the next launch returns to "Start Pair Setup" while the customisations persist. See P2-2 for a suggested UX guard.

## 7. Findings and prioritised improvements

### Positives (verified first-hand)

- Complete, coherent journey with no dead ends, on phone and tablet; journey order READ -> CHALLENGES -> STORY MATCH -> RESULT is visibly enforced by the journey strip.
- Pass threshold explicit and enforced: "Required to pass 80%" on the result screen; a 100% run unlocked story 2, and the map showed the new state (stars + glow).
- Vocabulary support is a strength: every word is tappable with a simple meaning (no highlight styling since the Option B round), key words keep their example sentence, every word offers a "Hear it" pronunciation button, and there is a key-word list sheet.
- Learner separation is visible in profile, progress and rewards; the active learner drives the progress header.
- Rewards loop reads visually: stars and coins on the result, gold stars on the map, story-2 glow.
- Honest UI: "Practice only" disclaimers on games, placeholder banners on unsupplied content, diagnostics screen with real numbers.
- Offline-first holds: all content is bundled and the save survives a true relaunch.
- Accessibility signals: the semantics tree was rich enough to drive all automation taps; XL text scale verified visually (30b); large tap targets throughout; reduced-motion honoured in code.

### P1 - fix before release or a client demo

1. **Progress "Accuracy" mixes game practice into activity questions.** Evidence: 28_progress.png shows Questions 7 / Correct 5 / Accuracy 71% while the same run's result was 5 of 5 (100%) and Average best stayed 100%. Mechanism: recordGameResult (lib/state/learning_state.dart:452-459) adds one question per trained skill for every game run and counts it correct only when the whole run had any correct answer; an abandoned Story Match run added two such questions. Suggestion: show activity accuracy and game practice separately on Progress (games already keep their own stats), or add a clarifying label.
2. **Result screen "Skills practised" chips are icon-only.** 24_result_more.png shows five visually identical orange circular-arrow glyphs without labels. Suggestion: add short labels or distinct icons per skill.
3. **Tablet reader composition.** 36_tablet_reader.png shows a large empty gap between the "Page x of y" row and the story card (the card is vertically centred inside a tall area) and very long text lines at 800 px width. Suggestion: constrain the reading column width (about 600 px) and tighten the vertical layout.
4. **Ordering activity text truncation on phone.** 15_activity_order.png: event rows ellipsize ("...down to the river ma...", "...helping their comm..."). Suggestion: allow two lines or shorter display text at phone widths.
5. **Activity app-bar title truncation on phone.** 12_activity_main_idea.png shows "The Whispering River - activi...". Suggestion: use shorter activity titles (for example "Main Idea - Story 1").

### P2 - polish for the next iteration

1. **Finished game card after an early exit** (21_game_finished_card.png) shows "You found 0 of 1 / Score 0%" without restating that the run was incomplete (the leave dialog said so). Suggestion: echo "run not completed" on the card.
2. **Pair setup can be completed with empty names**, leading to "Start Pair Setup" on the next launch (section 6). Suggestion: require names or explicitly allow nameless pairs.
3. **Avatar summary line omits hair colour** (04b). Confirm intent; add the colour token if the line is meant to be a complete summary.
4. **Story 1 shows the yellow "PLACEHOLDER STORY" banner in-app** (07_story_intro.png). Good honesty for development; decide whether to keep it for client demos.
5. ~~**"How to Play" copy says words can be heard** ("hear it in a sentence", 38_how_to_play.png) while word help is silent text only.~~ **Resolved 2026-10-18** in the Option B round: the copy now says "hear how to say it", and the word-help modal has a working "Hear it" button (device speech engine). Evidence: b3, b5 (section 11).

### Checks (not defects)

- Swipe-to-turn: implemented and widget-test verified; not exercisable through headless automation - one manual device check recommended.
- The Map / Games / Progress tooltips visible in a few screenshots are hover artifacts of the automation mouse, not app UI.
- Audio was not auditable headless; performance numbers below are web/headless, not device.
- Only story 1 has full content; stories 2-8 are flagged placeholders (by design, preserved verified behaviour).
- The five reading challenges contain no literal "sentence-building" activity; the closest matches are the sentence-meaning activity (17) and the Build The Story game (27/27b). Flagged for expectation management.

## 8. Test and performance signals

- flutter test: **71/71 passing** during the review; **75/75 passing** after the Option B round (2026-10-18), including four new tests for word help.
- flutter analyze: clean during the review and after the Option B round.
- In-app diagnostics from this session (web, headless, software rendering - **not** device numbers): startup 115 ms; 605 frames sampled; average build 7.75 ms; average raster 3.94 ms; worst frame 260.5 ms; 80 frames over 16.7 ms; navigation transitions 59-127 ms. On-device profiling is still outstanding (requires hardware).

## 9. Limitations and open items

- The design reference was received and evaluated (section 3); you chose Option B and it is implemented (section 11). The remaining Option A cosmetics and Option C were not taken up.
- No physical Android device (device-only items: audio, real-touch swipe, true performance, haptics).
- Headless Chrome frame timings are not representative of a phone.
- Spoken pronunciation ("Hear it") uses the device's own TTS engine; headless Chrome has no audio output, so the button, its wiring and its no-engine fallback are verified, but the sound itself needs one listen on a real device.
- Automated drag gestures for the reader swipe were inconclusive (see Checks).
- Only 2 of the 8 mini-games were exercised in this pass (Story Match, Build The Story); the other six are present and labelled in the hub.
- AppDev_v3 is not a git repository; all work is on disk only, and review additions live under review/.

## 10. Recommended next steps

1. ~~Review the design-alignment options in section 3 and tell me which to implement.~~ Done 2026-10-18: Option B implemented (section 11). If you want the remaining Option A cosmetics (tagline, yellow main buttons, A-D badges) as well, say the word.
2. Approve the P1 list (or a subset); I will implement it and re-capture the affected screens to refresh the evidence. Nothing will be implemented without your go-ahead.
3. Plan an on-device pass (profile build on a real phone/tablet): audio, swipe, performance, touch targets.
4. Release path: when ready, explicit authorization plus the release-keystore decision. The debug APK is not a release baseline and no APK will be produced without your authorization.

## 11. Option B implementation (2026-10-18, after the review)

Chosen scope (your instruction): every word in the story gets a meaning and a simple definition - even simple words like "the" - plus short audio pronunciation; and the highlight styling on story words goes away, since every word is now tappable.

What changed in AppDev_v3:

- **Content:** story 1 now ships a `word_help` dictionary covering every one of the 104 distinct words used across its four pages (93 everyday-word entries + the 11 existing key words). Definitions are short and child-friendly (for example "the - points to one special thing you both know. (the river)"). A test enforces 100% coverage, so future edits to the story text fail the suite if a word loses its meaning.
- **Reader:** every word on the page is tappable and no word is styled differently any more (the old teal underline is gone). A small tip line under the progress bar reads "Tap any word to see what it means and hear it."
- **Word help modal:** tapping any word opens the modal with its meaning; key words additionally show their example sentence. Every modal has a "Hear it" button.
- **Pronunciation:** "Hear it" uses the device's own text-to-speech engine (Android TTS / browser speech synthesis) through `flutter_tts`. No audio files are shipped (0 KB of assets, still offline-first); with TTS voices installed the word is spoken offline. If no engine exists the button stays silent instead of failing. The Android manifest carries the Android 11+ TTS service query.
- **Copy:** the word-list sheet now reads "Key words from ..."; the How to Play "Read" line now reads "Tap any word in the story to see what it means and hear how to say it." - this closes P2-5.
- **Key-word accounting unchanged:** only the 11 key words still count into "Words opened" for the learner; everyday words are help-only, so the verified progress semantics are untouched.

Verification:

- `flutter analyze`: clean. `flutter test`: **75/75 passing**, including four new tests (every word has a meaning; tapping an everyday word; key words keep their example; no highlight styling and every word tappable).
- Fresh screenshots captured from the running build after the change: b1 (reader page 1), b2 ("the"), b2b ("water"), b3 ("whispering"), b4 (word list), b5 (How to Play), b6 (reader page 4), b7 (tablet reader). The web build was served with the old service worker removed, so the captures really show the new build (the first attempt was caught serving the previous cached bundle and was redone).
- Honest limits: headless Chrome has no audio output, so the spoken sound itself was not listened to; one listen on a device is recommended. Word taps in these captures were aimed by coordinates measured from the screenshots - word spans are intentionally not separate screen-reader nodes, because making every word a stop while swiping would hurt the reading experience for assistive tech.

Still open from section 3 (not in this scope): Filipino/Cebuano meanings and a UI language setting (need client-supplied translations), the remaining Option A cosmetics, Option C structure questions, and the P1 improvements from section 7.

## 12. Avatar rendering round (2026-10-21, after the review)

The avatar character itself was rebuilt (audit: `planning/AVATAR_RENDERING_AUDIT.md`,
technology review: `planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md`, full
evidence and the open gate: `review/AVATAR_POC_REVIEW.md`).

What changed in AppDev_v3:

- **Character:** `lib/ui/avatar_painter.dart` is now an original layered 2.5D
  vector figure drawn entirely in code - ground shadow, back hair, neck,
  garment with shoulders and sleeves, expressive face, front hair, accessory -
  with one shared light direction. No image assets, no third-party licence,
  0 KB of download. The old ids, the `Avatar` model and the save format are
  unchanged.
- **Editor:** `lib/screens/avatar_screen.dart` is a visual editor - an animated
  preview card with a storybook backdrop, named option tiles (mini avatars or
  colour swatches), a "Surprise me" button, labelled semantics on every tile
  and a sticky bottom bar. The summary line now reads "Rich Cocoa - Braids
  hair - Trail Jacket" instead of raw ids.
- **Animation:** a calm idle loop (breathing, blink, tiny sway) on the editor
  preview only; static everywhere else and disabled under reduced motion.
- **Profile:** the learner list shows friendly labels ("Braids hair - Star
  Pin") instead of raw ids.
- Section 4 above (avatar verification) describes the **previous** renderer;
  the current one is the subject of `review/AVATAR_POC_REVIEW.md`.

Verification:

- `flutter analyze`: clean. `flutter test`: **94/94 passing** (19 new avatar
  tests: catalogue integrity, fallback ids, painting every option combination,
  repaint rules, animation and reduced motion, editor behaviour and semantics,
  per-learner persistence, save/reload round trip).
- `flutter build web --release` succeeds; the running app was captured again
  (a01-a09 in `review/screenshots/`): welcome, pair setup, the editor default
  and styled, the option tiles, reader 2, the map and the profile.
- The rendered result was reviewed **as an image** and ten art defects were
  found and fixed that code review alone would not have caught (hair ribbons
  beside the head, a veil over the cheek, a necklace-like collar, balloon
  sleeves, background leaking between arm and body, a headband-looking cap,
  faceted hair highlights, beady braids, a cape-like silhouette, a bright box
  on the chest). They are listed with cause and fix in
  `review/AVATAR_POC_REVIEW.md`, section 5.
- Honest limits: no physical-device performance numbers were taken (Phase 7
  still needs a phone), and the catalogue and the story environments are
  deliberately **not** expanded until the client approves the rendered
  characters.

## Appendix A - evidence index (57 files in review/screenshots/)

| File | Shows |
|------|-------|
| 01_welcome.png | Welcome screen, fresh state ("Start Pair Setup") |
| 02_pair_setup.png | Pair setup, empty name fields |
| 03_pair_filled.png | Pair setup with "Maya" and "Leo" typed |
| 04a_avatar_reader1_default.png | Avatar screen, Reader 1, default look |
| 04b_avatar_reader1_styled.png | Reader 1 styled (skin s4, braids, outfit c5, star pin) |
| 05_avatar_reader2.png | Reader 2 styled (spiky, cap, outfit c2); Finish Setup |
| 06_map.png | Adventure map before any story: story 1 shows the pair, everything else locked |
| 07_story_intro.png | Story 1 intro with placeholder banner and game preview; Start Reading |
| 08_reader_page1.png | Reader page 1 of 4 |
| 09_vocab_dialog.png | Vocabulary modal for "whispering" (meaning, example, Got it) |
| 10_word_list.png | Word list bottom sheet |
| 11_reader_page4.png | Reader page 4 of 4 with Take Activities |
| 12_activity_main_idea.png | Challenge 1, main idea (question, three choices, hint) |
| 13_activity_correct_dialog.png | "Great Job" correct-answer dialog |
| 14_activity_detail.png | Challenge 2, detail |
| 15_activity_order.png | Challenge 3, ordering, empty state (Check Order disabled) |
| 16_activity_order_filled.png | Ordering filled, ready to check |
| 17_activity_sentence.png | Challenge 4, sentence meaning |
| 18_activity_detective.png | Challenge 5, inference ("detective") |
| 19_game_story_match.png | Story Match board, round 1/4 |
| 19b_game_feedback.png | "Not that one" mismatch dialog with hint and Continue |
| 20_game_leave_dialog.png | Exit confirmation ("Keep Playing" / "Leave") |
| 21_game_finished_card.png | Finished card after leaving early (practice-only notes) |
| 22_result_top.png | Result top: celebration and "Story Complete!" at 100% |
| 23_result_stats.png | Result stats: attempt 100%, best 100%, required 80%, stars/coins, unlock card |
| 24_result_more.png | Result bottom: skills chips, game card, Back to the Map / View Progress |
| 25_map_after_win.png | Map after the win: gold stars at story 1; story 2 unlocked with glow |
| 26_games_hub.png | Games hub with the eight game tiles |
| 26b_games_hub_challenges.png | Games hub scrolled to the reading-challenges section |
| 27_game_build_story.png | Build The Story (word tiles) |
| 27b_game_build_story_tapped.png | Build The Story after tapping tiles |
| 28_progress.png | Progress dashboard for Maya (stats and story list) |
| 28b_progress_scrolled.png | Progress scrolled (per-story rows) |
| 29_profile.png | Profile: learner cards, active learner, settings entry |
| 30_settings.png | Settings: toggles, text size, data, import, diagnostics, reset |
| 30b_settings_xl.png | Settings with XL text size and live preview |
| 30c_settings_lower.png | Settings scrolled (lower section) |
| 31_diagnostics.png | Diagnostics measurements panel |
| 31b_diagnostics_overlay_on.png | Diagnostics with the frame overlay enabled |
| 32_map_with_overlay.png | Map with the live frame-overlay chip visible |
| 33_tablet_welcome.png | Tablet welcome with the pair's avatars (post-pairing) |
| 34_tablet_map.png | Tablet adventure map |
| 35_tablet_story2_placeholder_intro.png | Tablet: story 2 placeholder intro ("Read the placeholder page") |
| 36_tablet_reader.png | Tablet reader (story 1) |
| 37_library.png | Library with filters and story thumbnails |
| 37b_library_lower.png | Library scrolled (further stories) |
| 38_how_to_play.png | How to Play screen (journey explanation and offline note) |
| state_check_welcome.png | After a true reload: "Continue Adventure" with restored avatars |
| state_check_map.png | After reload and Continue: map restored in the saved state |
| b1_reader_page1.png | Reader after the Option B round: no highlights, tip line, every word tappable |
| b2_word_help_everyday.png | Word help for "the" - even the simplest words get a meaning; "Hear it" button |
| b2b_word_help_water.png | Word help for "water" |
| b3_word_help_key_word.png | Word help for key word "whispering" (meaning, example, Hear it) |
| b4_word_list.png | Word list sheet with the updated "hear it" copy |
| b5_how_to_play.png | How to Play with the corrected "Read" line |
| b6_reader_page4.png | Reader page 4 of 4 after the Option B round |
| b7_tablet_reader.png | Tablet reader after the Option B round |
| a01_welcome.png | Avatar round: welcome screen, fresh install |
| a02_pair_setup.png | Avatar round: pair setup before the editors |
| a03_avatar_editor_default.png | Avatar round: editor with the new renderer, default look |
| a04_avatar_editor_styled.png | Avatar round: Reader 1 styled (Rich Cocoa, Braids/Chestnut, Trail Jacket, Star Pin) |
| a05_avatar_editor_options.png | Avatar round: the option tiles (mini avatars, swatches, selected outline) |
| a06_avatar_editor_reader2.png | Avatar round: editor for Reader 2 |
| a07_avatar_editor_reader2_styled.png | Avatar round: Reader 2 styled (Golden Amber, Long/Auburn, Plum Pinafore, Coral Bow) |
| a08_map_avatars.png | Avatar round: both readers at the camp on the adventure map |
| a09_profile_avatars.png | Avatar round: profile with both learners' avatars and friendly labels |

## Appendix B - AppDev_v2 non-modification check (re-run today)

- Files modified after 2026-10-15 02:00 in AppDev_v2 (excluding the .godot cache): **0**.
- The newest files remain the user's own export: the Q-Tales-Client-Universal APK files, timestamped 2026-10-15 01:57:25.
- No writes to AppDev_v2 were made by this engagement; all capture tooling and evidence live inside AppDev_v3/review.
- **Re-checked after the avatar round (2026-10-21):** no file anywhere in AppDev_v2 has a modification time later than 2026-10-17; the newest source file is still `scripts/ui/map_canvas.gd` (2026-10-15). AppDev_v2 remains a read-only reference.
