# Q-Tales AppDev_v3 — Readability, Data, Audio and Analytics Upgrade

**Date:** 2026-10-22
**Scope:** the ten issues the client reported after installing the app on a
physical Android phone, plus the evidence for each one.
**Build under test:** `build/app/outputs/flutter-apk/app-release.apk`
**Platform of the screenshots and the numbers:** the web release build served
from `build\web` and driven in headless Chrome on the development machine.
They are **not** device measurements. The device numbers still have to come
from the phone.

---

## 1. The root causes behind the invisible text

The client saw white text on a light background. There was no hardcoded white
label anywhere near the learner names; the real causes were three of them:

| # | Root cause | Where | Fix |
|---|---|---|---|
| 1 | **Gold text on a gold surface.** The selected state of the gender chips, the segmented button, the letter badges and the "Best 90%" pill all used `goldDeep` (`#B8862A`) on `goldSoft` (`#FFE08A`). That measures **2.51 : 1**, so a selected label reads as a pale smudge at 13 px. | `pair_setup_screen.dart`, `q_tales_theme.dart`, `activity_host_screen.dart`, `game_shell.dart`, `library_screen.dart`, `story_result_screen.dart` | A new token `QTalesColors.goldInk` (`#6E4A0C`) measures **6.15 : 1** on the same gold and is used for every label that sits on gold. Icons keep the brighter gold, which is correct for decoration. |
| 2 | **Text styles without a colour inherit whatever is around them.** `QTalesType.body`, `.bodySmall` and `.label` carried no colour, so a label could take the colour of an ambient `DefaultTextStyle` — which is how white text ends up on a cream card. | `lib/ui/design/q_tales_tokens.dart` | Every style in the theme now carries an explicit colour (`textTheme`, `inputDecorationTheme`, `chipTheme`, `listTileTheme`, `switchTheme`, `radioTheme`, `checkboxTheme`, `sliderTheme`, `dialogTheme`, `cardTheme`, `progressIndicatorTheme`). Nothing in the app relies on inheritance any more. |
| 3 | **A typed name is not protected by the theme.** `InputDecorationTheme` in this Flutter version has no text-style parameter, so the colour of typed text came from whatever the field inherited. | `pair_setup_screen.dart`, `profile_screen.dart`, `settings_screen.dart` | The entered text is now set explicitly on every field with `QTalesType.body` in `inkStrong` (`#1F3B4B`, 11.56 : 1 on the white field). |

`test/readability_test.dart` now checks the ratios themselves, so a future
colour change cannot quietly break one again.

**Measured contrast of the theme on the app canvas**

| Token | On the canvas `#F7F0E2` | On a card `#FFFDF6` | On gold `#FFE08A` |
|---|---|---|---|
| `inkStrong` `#1F3B4B` | 10.37 : 1 | 11.56 : 1 | 9.12 : 1 |
| `ink` `#2E5266` | 7.36 : 1 | 8.20 : 1 | 6.47 : 1 |
| `inkSoft` `#44524E` | 7.23 : 1 | 8.05 : 1 | 6.35 : 1 |
| `inkMuted` `#5C6B66` | 4.94 : 1 | 5.50 : 1 | 4.34 : 1 |
| `goldInk` `#6E4A0C` | 6.99 : 1 | 7.79 : 1 | **6.15 : 1** |
| `goldDeep` `#B8862A` (the old colour) | 2.86 : 1 | 3.18 : 1 | **2.51 : 1** |
| `tealInk` `#173F3C` | 10.22 : 1 | 11.38 : 1 | 8.98 : 1 |
| `greenInk` `#1E4A28` | 8.97 : 1 | 9.99 : 1 | 7.88 : 1 |
| white on `teal` `#2B6F6F` | 5.82 : 1 | - | - |

`inkMuted` is the only token that sits just under 5 : 1 on the gold surface,
and it is never used for text on gold. Every other pairing clears 4.5 : 1.

---

## 2. Screens and files changed

**Readability**
- `lib/ui/design/q_tales_tokens.dart` — `goldInk`, `tealInk`, `greenInk`.
- `lib/theme/q_tales_theme.dart` — every text style, input, chip, list tile, switch, radio, checkbox, slider, dialog, card and progress indicator given an explicit colour.
- `lib/screens/pair_setup_screen.dart`, `profile_screen.dart`, `settings_screen.dart` — dark typed text, a darker selected chip.
- `lib/games/game_shell.dart`, `lib/screens/activity_host_screen.dart`, `library_screen.dart`, `story_result_screen.dart` — labels on gold now use `goldInk`.
- `lib/ui/design/storybook_widgets.dart` — `StorybookProgressRail` takes a fill colour.

**Cebuano**
- `lib/data/cebuano_vocabulary.dart` (new) — 104 curated English–Cebuano entries.
- `lib/services/translation_service.dart` (new) — the offline lookup and the fallback message.
- `lib/screens/story_reader_screen.dart` — the word panel shows the Cebuano, and the word list shows it too.

**Randomisation**
- `lib/games/answer_shuffle.dart` (new) — one shuffling helper for every surface.
- `lib/games/choice_round_game.dart` — the round is built once and kept.
- `lib/games/reading_hunt_game.dart`, `word_quest_game.dart`, `story_path_game.dart`, `clue_collector_game.dart` — options shuffled, correct index recomputed, duplicate options removed.
- `lib/games/build_story_game.dart`, `adventure_maze_game.dart`, `story_maker_game.dart` — the fixed seeds that made every launch identical are gone.
- `lib/screens/activity_host_screen.dart` — the story activities shuffle their options.

**Learner data**
- `lib/state/learning_state.dart` — slot-first learner resolution, a rename keeps the history, `confirmPair` no longer resets the active learner, `recordAnswer` saves each answer as it is given, the parse is transactional, the sound settings are applied on every launch.
- `lib/state/skill_analytics.dart` (new) — the skill map and the analytics builder.
- `lib/screens/progress_screen.dart` — rebuilt as a skill-level dashboard with a learner view and a pair view.
- `lib/ui/learner_switch.dart` (new) — the chip that shows who is being credited.

**Audio**
- `lib/services/music_service.dart`, `sound_service.dart`, `word_audio_service.dart`.
- `tools/make_sfx.py` (new), `tools/make_music.py` — the ambient loop was re-normalised.

**Motion**
- `lib/ui/illustration_view.dart` — the environment is split into a sky layer, a cloud layer, a land layer and a grass layer; the reader and the story intro use the animated version.

**Tests** — `test/readability_test.dart`, `test/randomization_test.dart`,
`test/learner_progress_test.dart`, `test/analytics_test.dart`,
`test/audio_test.dart`, `test/cebuano_test.dart` (new, 46 tests).

---

## 3. Before and after

| Screen | Before | After |
|---|---|---|
| Pair setup with two names | `review/screenshots/e02_pair_setup.png` | `review/screenshots/g01_pair_setup_names.png` |
| Word panel | `review/screenshots/e07_word_help.png` | `review/screenshots/g05_word_help_key.png` |
| Progress, first learner | `review/screenshots/e12_progress.png` | `review/screenshots/g10_progress_learner_one.png`, `g10b_progress_skills.png`, `g10d_progress_skill_cards2.png` |
| Progress, second learner | zeros | `review/screenshots/g12_progress_learner_two.png` |
| Pair view | not present | `review/screenshots/g13_progress_pair.png`, `g13b_pair_learners.png` |
| Story activity | fixed order | `review/screenshots/g07_activity_options.png` |
| Story Match | `review/screenshots/e11_game.png` | `review/screenshots/g15_story_match.png`, `g16_story_match_cards.png` |
| Settings | no sound control feedback | `review/screenshots/g17_settings.png` |

---

## 4. The word panel: English definition and verified Cebuano

The panel now shows, in this order: the word, the English meaning, the
Cebuano with a short note, the example sentence and the **Hear it** button.

**Worked example (from the capture, `g05_word_help_key.png`):**

| Field | Value |
|---|---|
| Word | `whispering` |
| Meaning | "speaking very softly, like a quiet secret" |
| **Cebuano** | **`hudhud`** — "To whisper. The river 'hudhud' is speaking softly." |
| Example | "The river was whispering to the village." |
| Audio | the device's own English voice, via the existing **Hear it** button |

A second example: `river` → `suba`.

**How the translations were made and what they are worth**

- The data is **curated and bundled**, not machine translated at runtime:
  `lib/data/cebuano_vocabulary.dart`, 104 entries covering **every** word a
  pupil can tap in the stories (the 11 key words plus the 93 everyday words of
  story 1). A test asserts that no tappable word is missing.
- Each entry uses the dictionary form a Grade 4 pupil would meet in a
  dictionary: the infinitive for a verb (`gud` — to buy), the plain noun for a
  thing (`merkado` — market), the plain word for an idea (`maayo` — good).
- Every entry that needs a note has one, and **five entries are flagged for
  review** (`friendly`, `something`, `tried`, `would`, and the wording of
  `remember`): either Cebuano has no single equivalent, or two English words
  map to the same Cebuano word and a teacher's eye is needed. The panel shows
  the note, so nothing is presented to a child as settled fact when it is not.
  **A native speaker should sign off on those five before classroom use.**
- There is no machine-translation model in the app, no download at runtime and
  no licence obligation: this is the project's own content.

**What was investigated and rejected**

- A free offline translation engine (Bergamot, Argos Translate and similar)
  was considered and rejected for the vocabulary panel: Cebuano is thinly
  supported in those models, the model files are tens to hundreds of
  megabytes, and a wrong translation is worse than no translation for a
  child. The brief explicitly ranks a curated dataset first.
- No online fallback was added: the app stays offline-first and a silent
  network call would contradict that.

---

## 5. What is randomised, and how it was tested

Three different things are now separated and each is verified.

| What | Is it randomised? | Where |
|---|---|---|
| **Answer-option order** | Yes, on every multiple-choice surface: the story activities, Reading Hunt, Word Quest, Story Path, Clue Collector and Build The Story's follow-up question. | `answer_shuffle.dart` |
| **Question order** | No. The questions stay in the authored order, so a story reads the same way each time. | - |
| **Distractor selection** | Not changed. The distractors are authored, so the difficulty does not drift. | - |
| **Card and tile order** | Yes, and unseeded: Story Match's cards, Build The Story's tiles, Story Maker's beats, the Adventure Maze's places. | the four games |

**The rules the helper enforces**

1. The correct answer is identified by its **value**, never by an index that
   was shuffled separately.
2. Its new position is recomputed from the shuffled list, so the app always
   marks the option the child actually tapped.
3. Duplicate options are removed, so a child never sees the same answer twice
   and the correct answer is never ambiguous.
4. The production shuffle is unseeded, so the order really changes between
   rounds and between launches; a test can pass a seeded `Random` to reproduce
   a run exactly.

**The bug this uncovered.** Reading Hunt and Word Quest shuffled their options
*while they built a round*, and the round was rebuilt on every access. The
list the child saw was therefore not the list the answer was judged against.
Measured over 2,000 simulated taps with five options, the right answer was
judged correct only **19.8 %** of the time — the child picked the right word
and was told they were wrong about four times in five. The round is now built
once and kept.

**The tests** (`test/randomization_test.dart`, 10 tests)

- every option stays paired with its original answer;
- exactly one position holds the correct answer, and the helper's index
  points at it;
- duplicates are removed;
- scoring is unchanged — the session's hit/miss and score are untouched;
- 20 different seeds produce more than three different orders;
- **every** answer position is reached across 200 seeds;
- an out-of-range answer index does not throw;
- the games and the activity screen are checked end to end.

The authored content also had the correct answer in the same slot every time
(`answer` was 0 or 1 in every activity, and `correct` was 0 in every
`story_path`, `clue_collector` and `build_story` block). That no longer
matters, because the app shuffles before it shows anything.

---

## 6. Two learners, two records

**The two root causes**

1. **Everything was credited to "whoever was active".** The story path
   resolved the learner at the *end* of the story from a global
   `activeStudentId`, while the game path captured it at the *start*. In a
   classroom where the teacher simply reads and plays, every answer was filed
   under reader 1 and reader 2 stayed at zero.
2. **`confirmPair` always reset the active learner to reader 1.** Saving an
   avatar — which the client can do at any time from Profile — snapped the
   active learner back to the first child, so the second child's work went to
   the first child.

**What changed**

- The learner is captured when the activity starts and passed to
  `recordAttempt`, so switching learners mid-story cannot misfile the work.
- `confirmPair` only fills in the active learner when there is not one.
- Pair setup resolves a learner **by slot first, then by name**, so a corrected
  spelling renames the learner in place and the history travels with them
  (before, a slightly different name minted a brand new learner with an empty
  record).
- A slot with no name holds no learner, so a result can never be filed
  against a learner that does not exist.
- A result whose learner id is unknown falls back to the active learner
  instead of being silently dropped.
- Each answer is saved the moment it is given (`recordAnswer`), so a child
  who stops halfway does not lose the work. The story summary at the end does
  not count it twice.
- `fromDict` is now transactional: a damaged learner entry cannot wipe the
  live progress.

**What was measured, in the real app** (`review/screenshots/`)

| | Maya (s1) | Leo (s2) |
|---|---|---|
| Stories attempted | 1 | 1 |
| Stories completed | 0 | 1 |
| Questions answered | 5 | 5 |
| Correct answers | 2 | 4 |
| Accuracy | 40 % | 80 % |
| Words opened | 2 | 0 |

The two learners have separate records, and the numbers are different because
the answers were different — the capture answered Maya's activities wrongly
on purpose and Leo's correctly.

The saved file after that run (`flutter.qtales_save.raw`):

```
active_id: s2
list: [('s1', 'Maya'), ('s2', 'Leo')]
  s1  stories: ['1']  skills: [main_idea, detail, ordering, sentence_meaning, inference]
  s2  stories: ['1']  skills: [main_idea, detail, ordering, sentence_meaning, inference]
team attempts: {'1': 2}
```

The team counter is shared, as it should be. The two records are not.

**Data protection.** No existing learner record is erased and no progress is
reset. The save format keeps `version: 3`; the two new keys inside a
learner's progress block (`items` and `log`) are additive, and a learner saved
by the earlier version simply has neither, with their existing skill totals
still counted. A test loads a hand-written legacy save and checks that the
progress survives.

---

## 7. The dashboard

`review/screenshots/g10_progress_learner_one.png` (summary),
`g10b_progress_skills.png` (the recommendations), `g10d_progress_skill_cards2.png`
(the skill cards) and `g13_progress_pair.png` / `g13b_pair_learners.png` (the
pair view).

**Learning areas** — each skill the content actually uses, grouped by area:

| Area | Skills |
|---|---|
| Vocabulary knowledge | Vocabulary |
| Sentence structure | Sentence meaning |
| Reading comprehension | Main idea, Details |
| Contextual understanding | Inference |
| Story sequencing | Story order |

**Each skill shows** the questions answered and how many were right, the
accuracy, the accuracy of the last five answers, whether the learner is
improving or needs a revisit, and the specific questions that need more
practice.

**The denominator is the number of questions actually answered.** A story that
was never opened is not counted as a wrong answer, and a skill with no
answers shows **"Not enough attempts yet"** rather than 0 %.

**The recommendations are derived from the results**, never invented. A skill
below 80 % produces a line such as *"Look for the small details in the story.
0 of 1 correct so far."*, and tapping it opens that story so the learner can
practise. With no evidence at all the dashboard says so plainly.

**Three views, kept apart**

- **This learner** — the individual record.
- **The pair** — the shared progress: stories completed together, stars, coins
  and badges, plus a row per learner so a teacher can see at a glance that the
  two children are not being confused with each other.
- There is no class view, because the app has no class-management feature.

---

## 8. Music, sound effects and pronunciation

**What was wrong**

- The music service was only told what to do **when a save file existed**
  (`learning_state.dart` called the audio engine from `_settingsFrom`, which
  only ran if `readPrimary` returned something). On a fresh install the
  Settings switch showed music as **on** while the engine stayed disabled, and
  nothing ever played no matter how many times the child tapped.
- The old "sound effects" were the operating system's click and a vibration.
  The engine calls the window's `playSoundEffect`, so they are governed by the
  device's **touch-sound** switch — with it off, the app produced no sound at
  all. `incorrect` and `celebrate` produced no sound even with it on, because
  they only vibrated.
- The ambient track was normalised to a 0.30 peak: **-22.2 dBFS RMS**, which
  is at the very bottom of the audible range on a phone speaker, and the
  player then set it to 32 % volume — **-32.1 dBFS RMS** in practice.

**What changed**

- The audio engine is configured on **every launch**, with or without a save.
- Four real sounds are synthesised by `tools/make_sfx.py` and played through
  an `audioplayers` pool: a soft tap, a rising two-note chime for a right
  answer, a gentle low pair of notes for a wrong answer, and a short
  arpeggio for a reward. The haptic stays as an addition, never as a
  replacement for the sound.
- The ambient track was re-normalised to a 0.75 peak: **-14.2 dBFS RMS**, and
  the player level raised from 0.32 to 0.50, giving about **-20 dBFS RMS** on
  the device — audible, and still quiet enough to sit under a teacher reading.
- The music switch and the sound-effect switch are genuinely independent:
  turning the effects off mutes the chime but leaves the music alone, and
  neither touches the word pronunciation.
- **Settings → Sound → "Try the sound"** plays a chime and speaks a word, and
  says plainly when the device has no English voice installed.
- The speech service no longer latches itself off after one failure, and it
  reports "no voice installed" instead of leaving a silent button.
- The music pauses when the app is backgrounded, never overlaps itself (there
  is one player for the whole process), and a stop that arrives while the
  fade-in is still running is queued rather than dropped.

**Audio is untested on the phone.** The code path is exercised by the test
suite and the assets are in the APK, but the only honest claim about the
speaker is that the files are 88 KB of synthesised sound at a measured level
— not that a child heard it. That still needs the device.

---

## 9. Motion in the story pages

The environment is now drawn in four layers:

| Layer | Repaints? | Area |
|---|---|---|
| Sky and sun | no | full |
| Drifting clouds | **yes** | the top 46 % of the banner |
| Land, hills, landmark, foreground | no | full |
| Swaying grass | **yes** | the bottom 16 % of the banner |

Only the two small bands repaint while the reader is open, and the land is
painted once. The clouds move at three depths and take about **96 seconds** to
cross the banner, so they never race past a reader. The grass leans and comes
back. Under the operating system's "remove animations" setting the same
picture is drawn with no motion at all, and Flutter mutes the ticker when the
reader is covered or the app is backgrounded.

**Measured on the story page** (web, headless Chrome, software raster, this
machine — not device numbers):

| | Map screen | Story page |
|---|---|---|
| Startup | 115 ms | 135 ms |
| Frames sampled | 187 | 181 |
| Average build | 4.36 ms | 3.25 ms |
| Average raster | 20.58 ms | 7.08 ms |
| Worst frame | 434.60 ms | 141.50 ms |
| Frames over 16.7 ms | 36 (19 %) | 17 (9 %) |

For comparison, the same measurement before this round reported a startup of
178 ms, an average build of 7.40 ms, an average raster of 36.34 ms and 110
frames over 16.7 ms on the map.

---

## 10. Games

The eight mini-games keep their mechanics, their scoring and their difficulty.
This round changed what was wrong with them:

- the answer cards now shuffle their options, and the correct answer is
  recomputed, so a child cannot learn the position;
- the card, tile and beat orders are shuffled unseeded, so a game does not
  open in the same arrangement every time;
- the fixed answer in the authored content no longer matters;
- the letter badge (A, B, C) follows the option the child actually sees;
- the right and wrong sounds now come from the app's own synthesised effects
  instead of the operating system's click;
- a hint costs one of the three hints and explains the direction without
  giving the answer away.

---

## 11. Automated tests and build

```
dart format --set-exit-if-changed lib test   ->  exit 0, 86 files
flutter analyze                                ->  No issues found
flutter test                                   ->  163 tests, all passed
flutter build apk --release                    ->  Built app-release.apk (51.5MB)
```

The suite grew from 103 to 163 tests. The new groups:

| File | Tests | Covers |
|---|---|---|
| `test/readability_test.dart` | 6 | the contrast of every theme colour, the typed name, the answer states |
| `test/randomization_test.dart` | 10 | the helper, the two games, the activity screen |
| `test/learner_progress_test.dart` | 16 | distinct ids, separate records, the switch, the restart, the legacy save, the damaged save, the rename, the avatar reset, the partial story |
| `test/analytics_test.dart` | 8 | the denominator, the empty states, the categories, the weak items, the recommendations |
| `test/audio_test.dart` | 8 | the two switches, the launch without a save, the persistence, one player, the missing engine |
| `test/cebuano_test.dart` | 8 | the lookup, every story word covered, the review flags, the fallback |

Two existing test files were updated because the app changed underneath them:
the progress dashboard test now checks the new dashboard, and the reader
tests wait a fixed moment instead of `pumpAndSettle` — the story banner now
animates for as long as the page is open, so "wait until nothing moves" would
never finish.

---

## 12. Dependencies, assets and licences

**New dependencies: none.** The build still uses `audioplayers` and
`flutter_tts`, which were already there. No engine, no paid service, no
account, no key, no runtime download.

| Asset | Source | Licence | Size |
|---|---|---|---|
| `qtales_tap/correct/incorrect/celebrate.wav` | `tools/make_sfx.py` (this project) | original work | 88,374 B |
| `qtales_ambient.wav` (re-normalised) | `tools/make_music.py` (this project) | original work | 705,644 B |
| Cebuano vocabulary | `lib/data/cebuano_vocabulary.dart` (this project) | original work | text |
| `Baloo2-Variable.ttf`, `Nunito-Variable.ttf` | Google Fonts | SIL OFL 1.1, licence text bundled | 960,132 B |
| Every illustration | `lib/ui/*.dart` | original code artwork | 0 B of assets |

The APK's third-party content is still **two OFL fonts and nothing else**.

---

## 13. The APK

```
C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\
  build\app\outputs\flutter-apk\app-release.apk
```

| | |
|---|---|
| Size | **54,011,199 bytes (51.5 MB)** |
| Built | 2026-10-22 04:52 |
| Mode | release — AOT, R8 minification and resource shrinking on |
| Package | `com.qtales.q_tales` 1.0.0 (1) |
| SDK | minSdk 24, targetSdk 36, compileSdk 36 |
| ABIs | arm64-v8a, armeabi-v7a, x86_64 |
| Permissions | **no internet permission**; only Flutter's own generated receiver permission |
| Signed with | the debug key (`signingConfig = signingConfigs.getByName("debug")`) — **unchanged** |

Verified inside the archive: the five audio files, the eight story files, both
fonts and both OFL licence texts.

**The signing configuration has not been touched.** No release keystore has
been supplied, so this build is for installing on your own phone and testing
— it must not be distributed. The keystore item in `RELEASE_CHECKLIST.md` is
still open.

**AppDev_v2 is untouched**: 0 files in it have been modified since
2026-10-17.

---

## 14. What is still open

1. **Nothing here has been run on the physical Android phone.** The
   screenshots and every number in this report come from the web release
   build on this machine. The device checks are: the music and the four
   effects are audible at the new levels, the story page animates smoothly on
   the phone's GPU, and the frame and memory numbers in Settings → Diagnostics.
   Please send that screen after a full journey.
2. **The five flagged Cebuano entries need a native speaker's sign-off**
   (`friendly`, `something`, `tried`, `would`, and the wording of
   `remember`) before the app is used as classroom material.
3. **Stories 2 to 8 are still placeholders** (`content_ready = false`). The
   environment system paints all eight, but the text does not exist yet.
4. **No release keystore**, so this APK is not distributable.
5. **The Android 24–28 path uses the legacy OpenGL renderer** (Impeller is
   the default only from API 29). The visual check on the phone should
   include a device on API 24–28 if the school has one.
6. The browser build keeps its save in browser storage, which can be cleared
   by the browser. That is a browser rule, not an app defect, and the Android
   build writes real files.

---

## 15. Reproducing this

```bash
# format, analyse, test
dart format --set-exit-if-changed lib test
flutter analyze
flutter test

# the web build used for the screenshots
flutter build web --release
python -m http.server 8080 --bind 127.0.0.1 --directory build\web
# chrome --remote-debugging-port=9333 --headless=new --user-data-dir=<temp>
python review\capture_upgrade_round.py        # the screenshots g01..g17
python review\measure_web_frames.py            # the map screen numbers
python review\measure_reader_frames.py         # the story page numbers

# the release APK
flutter build apk --release
```

The capture scripts and the measurement scripts are in `review/`, and they
print every tap they make, so a run can be checked line by line.
