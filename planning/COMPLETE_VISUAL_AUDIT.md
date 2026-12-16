# Complete Visual Audit — Q-Tales (AppDev_v3)

**Project:** Q-Tales — `AppDev_v3` (Flutter 3.41.8 / Dart 3.11.5, Android minSdk 24, Flutter web for review)
**Date:** 2026-10-21
**Scope:** every screen, the shared visual components, the painting/animation layer, the asset inventory, the accessibility surface of the visuals, and the measurable redraw/animation behaviour.
**Method:** direct reading of all 54 Dart files in `lib/` (306 KB of source), the asset tree, `pubspec.yaml`, the existing test suite, plus the 66 captured screenshots in `review/screenshots/` and the supplied design reference (`review/reference/design_reference.jfif`).
**Companion documents:** `planning/AVATAR_RENDERING_AUDIT.md` (avatar deep-dive, already implemented), `planning/AVATAR_RENDERING_TECHNOLOGY_REVIEW.md` (avatar toolchain), `planning/PHASE1C_PERFORMANCE_AUDIT.md` (host measurements), `review/VISUAL_ACCEPTANCE_REVIEW.md` (first full visual pass).

> **No performance claim in this document is measured on a phone.** Everything below is either read directly from the source or counted with a script. Device numbers still require the Phase 7 hardware run.

---

## 1. Executive summary

The application is **functionally complete and educationally sound but visually split in two**.

One half of the codebase is a genuine, hand-built illustration engine: the avatar character (`avatar_painter.dart`, 46 KB), the painted game surfaces (`game_art.dart`, 10.5 KB), the environment dioramas (`illustration_view.dart`, 7.5 KB), the adventure map (`adventure_map_view.dart`, 13.9 KB), the reward hero and the storybook backdrop. All of it is procedural vector painting — no bitmap assets at all, so the whole art layer costs **0 KB of download** and is crisp at every size.

The other half is stock Material: 11 of the 17 screens are built almost entirely from `Card`, `ElevatedButton`, `AlertDialog`, `ChoiceChip` and `ListTile`, with no shared theme, no painted surface, and no depth language. The two halves meet on the same screens, which is why the result reads as "a well-behaved form UI with a painted map bolted on".

Quantified, this is measurable rather than a matter of taste:

| Measure | Value | Where it comes from |
|---|---|---|
| Distinct colour literals in `lib/` | **143** across 243 usages | script over all `0xRRGGBB` literals |
| Colours used by the **painting** layer | 41 (avatar) + 30 (game art) + 24 (map) + 23 (illustration) + 10 (backdrop) | per-file count |
| Colours used by the **screen** layer | 1–4 per screen in 17 of 17 screens | per-file count |
| Screens with a painted component | 7 of 17 | screen inventory, §3 |
| Screens that are ≥ 90 % stock Material | 8 of 17 | screen inventory, §3 |
| Binary image assets in the whole app | **0** | `assets/` tree + `pubspec.yaml` |
| Continuous animation mechanisms | 2 (avatar idle 60 fps, map ticker 12 fps) | animation audit, §6 |
| Animation mechanisms that keep running while the screen is covered | **1** (the map ticker) | animation audit, §6.4 |
| Themed (non-default) dialogs in the app | **0** | every feedback surface is `AlertDialog` |

**The five biggest gaps, in order of visual impact**

1. **The Adventure Map is the only fully illustrated "world"**, and even it is a flat painter: one gradient sky, three plain hill ranges, a stroked road and river, and 46 props that are literally the same circle-and-rectangle tree. There is no depth separation, no raised platform with real shadow, no foreground layer, no parallax, and no environmental storytelling. The reference mockup has all of these.
2. **There is no design system.** 143 colour literals, one `ThemeData` built from a single seed colour, and no shared components — so every screen invents its own buttons, cards and modal. The same action ("Continue") looks different on the map, in the reader and in a game.
3. **Eight screens are flat**, including the ones a teacher or parent uses most (pair setup, settings, diagnostics, games hub, progress) and two of the eight mini-games (`word_quest_game`, `story_path_game` have *no* custom art — the "Story Path" game draws no path).
4. **Opening is a splash, not a storybook.** The welcome screen is a `Card` on a static painted backdrop with a `Text` title. There is no title animation, no book, no reveal, no greeting avatar, no particles — none of the ten beats the mandate lists.
5. **Motion is uncoordinated and has one real defect.** Durations are ad-hoc (160 ms / 220 ms / 1500 ms / 5200 ms / 83 ms), three different curves, no shared motion tokens, and the map's 12 fps full-screen repaint with a `MaskFilter.blur` keeps running under the **entire** read → activities → game → result journey because the `/stories` route is never popped.

**What must not be lost.** Everything the brief protects is intact and independently tested: the READ → ACTIVITIES → GAME → RESULT order, the 80 % threshold, best-score retention, reward idempotency, per-learner separation, the save format and its migration/quarantine safeguards, offline operation, and portrait-first layout. 94 tests pass, `flutter analyze` is clean.

---

## 2. The visual identity in the app today

### 2.1 Palette (measured)

The colours that recur most are all reasonable on their own — forest green `0xFF4C9A6A` (13 uses), parchment `0xFFFFF6E5` (7), leaf `0xFF3F7D4E` (7), gold `0xFFE9C46A` (7), bark `0xFF7B4B2E` (6), teal `0xFF2B6F6F` (6), sky blue `0xFF3A7CA5` (5), ink blue `0xFF3A6B8A` (5), coral `0xFFE76F51` (4), water `0xFF6FB3D2` (4).

The problem is not the hues; it is that:

- there is **no named token layer** — the same intent is expressed as five different greens (`0xFF4C9A6A`, `0xFF3F7D4E`, `0xFF2F6B3A`, `0xFF6E9E6B`, `0xFF8FCB7C`) and three different "correct answer" greens (`0xFF4C9A6A`, `0xFF2A9D8F`, `0xFFDCF3E4`);
- **state colours are not shared** between the map, the journey strip, the games and the reward hero — a completed story is gold `0xFFE9C46A` on the map, green `0xFF4C9A6A` in the journey strip, and `0xFF2A9D8F` in the reward hero;
- the theme is generated from one seed (`ColorScheme.fromSeed(seedColor: 0xFF2B6F6F)`) and its derived tones (primary/secondary/tertiary/error/surface) are therefore **unpredictable per surface**, which is why cards look slightly different in tone across screens.

### 2.2 Typography

Two variable OFL families are bundled and used consistently: **Baloo2** (headings, buttons) and **Nunito** (body). Line heights are set (1.35) and the app multiplies the system's text scale rather than replacing it (`app.dart:43-47`), which is the right accessibility behaviour.

Gaps: only 5 text styles are themed (`headlineMedium`, `titleLarge`, `bodyLarge`, `bodyMedium`); everything else falls back to Material defaults with the default (Roboto) family — visible in dialogs, `ListTile` subtitles, `Chip` labels and the diagnostics dump. Headings are one size (42 pt on the welcome card, `titleLarge` elsewhere); there is no display/heading scale, no caption style, and no defined question/answer style, so a quiz question and a chip label are the same size.

### 2.3 Surfaces, shape, elevation

- Radius values in use: 2, 3, 8, 10, 12, 14, 16, 18, 20, 30 — **ten different corner radii**, none of them a token.
- Shadows: `elevation: 2` on the welcome card, `BoxShadow` on the avatar preview card, **nothing anywhere else**. The reference look depends on soft, directional shadow under every raised surface.
- Cards are all default Material `Card` (surface tint, 1 dp outline, no shadow), so an illustrated card, a form card and a modal card are indistinguishable.
- Icons: Material Icons throughout, plus **raw emoji characters** used as illustrations in four places — `📖 🧩 🎮 🌟` on How To Play, `⭐` as the game "reward hero", and the game-hub emoji glyphs inside `CircleAvatar`.

### 2.4 Depth and light

There is a single, deliberate light direction (upper-left) in the painted layers, and it is respected. But there is:

- no **cast shadow** under the map's level platforms (the platform is a flat ellipse + a darker rectangle, painted on top of the terrain, so it reads as a sticker, not a raised object);
- no **background/foreground separation** on the map — everything is one flat layer over one gradient;
- no **parallax** anywhere;
- no highlight pass on the map's road, river or platforms.

---

## 3. Screen-by-screen inventory

Route → file → current visuals → illustration share → verdict → what it needs.

### 3.1 Opening and setup

| Route | File | What is on screen | Illustrated? | Verdict | Needs |
|---|---|---|---|---|---|
| `/` | `welcome_screen.dart` | `StorybookBackground` backdrop, one Material `Card`, 42 pt `Q-Tales` text, `ElevatedButton`, two `TextButton`s, optional yellow save-warning banner, two 72 px avatars when a pair exists | Backdrop + avatars only | **Mixed** — painted world, plain card | Opening sequence (Phase 5); storybook title plate; illustrated Start button; the "Read · Explore · Understand" strapline from the reference |
| `/pair` | `pair_setup_screen.dart` | `AppBar` + two `Card`s with `TextField`, `DropdownButtonFormField` (Boy/Girl), one `ElevatedButton` | **None** | **Flat** | Reader cards with live avatar portraits, illustrated panel, gender as painted toggle; the dropdown uses the deprecated `initialValue` (line 80) so it can silently show the wrong value |
| `/avatar` | `avatar_screen.dart` | Preview card (gradient, painted backdrop, animated avatar), summary line, 5 option sections of named tiles, sticky bottom bar | **Fully painted** (new renderer, 2026-10-21) | **Complete** | Keep; small polish (tile labels wrap to 2 lines; the preview card is clipped by the hill) |

### 3.2 Home / map / library / intro

| Route | File | What is on screen | Illustrated? | Verdict | Needs |
|---|---|---|---|---|---|
| `/stories` | `story_list_screen.dart` | `AppBar` + full-bleed `AdventureMapView` + bottom quest `Card` | Map is painted | **Mixed** | See §4 (map redesign): layered world, raised platforms with real shadow, illustrated quest card with a thumbnail, distinct level states, restrained motion |
| `/library` | `library_screen.dart` | `AppBar` + 4 `ChoiceChip` filters + list of `Card` rows, each with a 92×66 `EnvironmentIllustration` | 25 % of each row | **Mixed** | Illustrated story cards (reference shows a picture + number badge + title), raw id `"${s.id}. ${s.title}"` removed from the title line |
| `/intro` | `story_intro_screen.dart` | `StorybookBackground` + big text `Card` + tinted `Card`/`ListTile` about the game + `ElevatedButton` | Backdrop only | **Mixed** | Add the environment diorama (it exists!), a proper title plate, and remove the developer `placeholder_note` from the user-facing surface (every story JSON carries `"PLACEHOLDER STORY - replace with client legend"`) |

### 3.3 Reading, vocabulary, activities

| Route | File | What is on screen | Illustrated? | Verdict | Needs |
|---|---|---|---|---|---|
| `/reader` | `story_reader_screen.dart` | `JourneyStrip`, 110 px `EnvironmentIllustration`, page counter + bar, tip line, story text `Card` with every word tappable, key-word `ActionChip`s, Previous/Next buttons | Strip + illustration | **Mixed** | A real story-page look (paper texture, page edge, drop cap or illustration band), illustrated word chips instead of `ActionChip`, themed page-turn animation with shared motion tokens |
| word modal | `story_reader_screen.dart:78-105` | `AlertDialog`: word, meaning, example, "Hear it" `FilledButton.tonalIcon`, "Got it" | **None** | **Flat** | First-class modal: illustrated header, translation columns (English/Filipino/Cebuano as in the reference), pronounced word card, custom enter/exit animation |
| `/activity` | `activity_host_screen.dart` | `JourneyStrip`, prompt, `Card` with the sentence, `ActionChip` answer rows, `ElevatedButton` answers, hint text | **None** | **Flat** | Illustrated instruction band, tactile answer cards, clear selected/correct/incorrect states, themed feedback modal |

### 3.4 Games

| File | Illustrated content | Verdict | Needs |
|---|---|---|---|
| `game_shell.dart` | none of its own — stock `AppBar`, `LinearProgressIndicator`, `OutlinedButton`, `AlertDialog` | **Flat chrome** | Themed shell: painted progress rail, illustrated exit/feedback dialogs, shared answer-button component |
| `story_match_game.dart` | Whole board painted (`StoryCard` faces) | **Complete** | Card-back icon is a Material glyph; add a flip animation |
| `reading_hunt_game.dart` | Options painted as props (`PropPainter`) | **Complete** | `PropPainter` falls back to a **featureless grey circle** for unknown names — story 1's "Vegetables", "Sign" and "Vendors" all hit that branch (3 of 5 options in round 2 are blank discs) |
| `build_story_game.dart` | Word tiles painted | **Mixed** | `PaintedWordTile` supports `used`/`selected` but no caller ever sets them → a tapped tile looks identical to an untapped one |
| `story_maker_game.dart` | Word tiles painted | **Mixed** | Same unused tile states; the picked-beats box is a numbered text list instead of a painted sentence tray |
| `clue_collector_game.dart` | Clue cards painted | **Mixed** | Closed clue shows the literal text `"Clue 1 - tap to open"` instead of a picture; open clue shows a Material `Icon` |
| `adventure_maze_game.dart` | Maze ground painted (64 px tall) | **Mixed** | The painted ground is a thin strip and has **no walls or junctions**; "Not started yet" text before the first step |
| `choice_round_game.dart` + `word_quest_game.dart` | **none** | **Flat** | Word Quest has no art at all; the correct answer is signalled only by a background colour swap |
| `choice_round_game.dart` + `story_path_game.dart` | **none** | **Flat** | "Story Path" draws no path — a vertical stack of stock buttons |
| `choice_round_game.dart` + `story_path_game.dart` / `reading_hunt_game.dart` | shared prompt is a text-only tinted `Card` | **Mixed** | The same frame surrounds illustrated options in one game and stock buttons in another |

### 3.5 Results, progress, profile, settings

| Route | File | What is on screen | Illustrated? | Verdict | Needs |
|---|---|---|---|---|---|
| `/result` | `story_result_screen.dart` | `JourneyStrip`, 150 px diorama, `RewardHero`, stats `Card`, unlock `Card`, skill `Chip`s, game `Card`, buttons | Hero band only | **Mixed** | The hero medallion is **two empty circles with no number in them**; skill chips show raw keys such as `sentence_meaning`; everything below the hero band is default Material |
| `/progress` | `progress_screen.dart` | `HubNav`, learner `ChoiceChip`s, stats `Card` with 7 raw numbers, per-story `ListTile`s with a `CircleAvatar` showing the **raw numeric id**, skill bars | **None** | **Flat** | Illustrated story thumbnails instead of number discs; a readable stat block with named values and a small painted chart |
| `/profile` | `profile_screen.dart` | `HubNav`, reader `Card`s with 56 px avatars + edit/face buttons, active-learner chips, Settings button | Avatars only | **Mixed** | Rename dialog is a stock `AlertDialog` with a bare `TextField`; gender is still printed as a raw internal value (`boy`) |
| `/games` | `games_screen.dart` | `HubNav`, story `DropdownButtonFormField`, 8 game `Card`/`ListTile` rows with an **emoji glyph in a `CircleAvatar`**, 5 challenge rows | **None** | **Flat** | Painted game tiles with a real icon, category colour and a progress hint (the reference shows exactly this) |
| `/settings` | `settings_screen.dart` | `AppBar`, `SwitchListTile`s, `SegmentedButton` text size, preview `Card`, import/reset `ListTile`s, **3 stock `AlertDialog`s**, `SnackBar` | **None** | **Flat** | The most stock-Material screen in the app; the "Text size" `ListTile` (61-65) has no trailing control and no `onTap` — a dead row |
| `/diagnostics` | `diagnostics_screen.dart` | `HubNav`-free `AppBar`, teacher `Card`, `SwitchListTile`, a `Card` with the raw metrics dump in a **non-monospace** font, 3 `OutlinedButton`s | **None** | **Flat** | Intentionally a dev screen, but it should still use the shared card/button language; a mono font for the numbers |

### 3.6 Shared components

| Component | File | State |
|---|---|---|
| `StorybookBackground` | `storybook_background.dart` | One gradient sky, one sun, three hill ranges, a meadow, one path, three trees. Static, `shouldRepaint => false`. Cheapest possible backdrop — but it is the *same* painting on every screen, so the app has one background, not a world. |
| `EnvironmentIllustration` | `illustration_view.dart` | 8 environment dioramas (river, mountain, forest, old house, marketplace, big tree, village, landmark). Composed as sky → sun → 2 hill ranges → ground → landmark → fringe. Static. This is the strongest reusable illustration asset in the app and it is used in only 3 places (reader, result, library thumbnail). |
| `AdventureMapView` | `adventure_map_view.dart` | Static terrain layer + 12 fps marker layer. See §4. |
| `JourneyStrip` | `journey_strip.dart` | 4 dots with 9 px uppercase labels. `gameAvailable` is never set to `false` by any caller → the locked/lock state is dead code. |
| `HubNav` | `hub_nav.dart` | Stock `NavigationBar` with 4 stock icons. `LibraryScreen` uses `HubNav(selected: 0)`, so the Library highlights "Map". |
| `RewardHero` | `reward_hero.dart` | 100 % painted: burst, 5 stars popping with `easeOutBack`, medallion, confetti. 1500 ms, then stops. The medallion has **no number in it**. |
| `game_art` | `game_art.dart` | 4 painted surfaces (story card, prop, word tile, maze ground) used by 6 of 8 games. `StoryCardPainter.shouldRepaint` ignores its `tints` field (line 76) — latent bug, currently unreachable. |

### 3.7 Counting the split

| Category | Screens | Painted component present | ≥ 90 % stock Material |
|---|---|---|---|
| Opening / setup | 3 | 2 | 1 (`/pair`) |
| Home / map / library / intro | 4 | 3 | 0 |
| Reading / vocabulary / activities | 3 | 2 | 1 (vocabulary modal) |
| Games (shell + 8 games + finish screen) | 10 | 4 | 4 |
| Results / progress / profile / settings / diagnostics | 5 | 2 | 3 |
| **Total** | **17 (+ game shell)** | **13** | **8** |

---

## 4. Adventure Map — specific findings

The map is the screen the mandate calls the primary reference, so it gets its own section.

**What it has today**
- One vertical gradient sky (blue → pale green → grass) — `adventure_map_view.dart:162-176`.
- Three flat hill ranges built from quadratic bumps — identical shape logic in three places in the codebase (`storybook_background.dart:66`, `adventure_map_view.dart:238`, `illustration_view.dart:89`).
- A river and a road drawn as **stroked paths** with round caps — flat ribbons, no banks, no depth.
- 46 props from a fixed `Random(7)` seed: a circle on a rectangle (tree) or a grey ellipse (rock) — **one tree shape for the whole map**.
- Markers: an ellipse + a rectangle "platform" (a 44×15 ellipse over a 15-unit wall), a landmark glyph per environment, 1–5 gold dots for the score, a padlock for locked stories.
- The reader pair as two 44×44 avatars at the camp.
- A breathing gold glow (with `MaskFilter.blur`) on the next available story.

**What the reference has, and what is missing here**

| Reference element | Present? | Note |
|---|---|---|
| Layered mountains with distinct value planes | Partly | Three ranges, but each is a flat fill with no highlight edge, no snow, no rock detail |
| Dense but readable forest | Partly | 46 identical trees; no clusters, no canopy overlap, no depth ordering beyond y |
| Winding golden path | Partly | A flat stroked ribbon; the reference path has soft edges, a shadow and a highlight |
| River with a bridge | Partly | River yes, **bridge no** |
| Houses / small environmental details | No | Only the two camp avatars |
| Raised stone/wooden platforms | Partly | Platform exists but has **no cast shadow** → it reads as a sticker on the terrain, not a raised object |
| Soft platform shadows + highlights | No | No `drawShadow`, no gradient on the platform top |
| Consistent light direction | Partly | Props have a small offset shadow; the platform and the landmarks have none |
| Completed / current / locked distinction | Partly | Gold ring vs grey padlock vs gold glow — the *current* state is communicated only by the glow, and the platform colour barely changes |
| Illustrated current-player avatar | Partly | Present at the camp only, at 44 px |
| Bottom quest card with a thumbnail | No | The quest card is a white `Card` with two lines of text and a "Go" button |
| Bottom nav with illustrated icons | No | Stock `NavigationBar` |

**Interaction and motion**
- Hit testing: full-marker rectangle with a 14 px radius (`_hitTest`, line 135) — good, generous.
- Screen-reader targets: 64×64 transparent semantics boxes per marker — good, and verified in the acceptance review.
- The 12 fps ticker repaints a **full-screen** marker layer and **never stops while the route is covered** (§6.4).
- No animation on: selecting a level, completing a level, unlocking a level, or the reward moment — the only map motion is the glow.

---

## 5. Asset inventory

| Category | Files | Size | Format | Licence |
|---|---|---|---|---|
| Fonts | `Baloo2-Variable.ttf`, `Nunito-Variable.ttf` | 960 KB | variable TTF | SIL OFL 1.1 (Google Fonts) |
| Story content | 8 JSON files | 69 KB | JSON | copied verbatim from AppDev_v2 (placeholder) |
| Audio | `qtales_ambient.wav` | 689 KB | WAV, 16 s loop | original, composed by `tools/make_music.py` |
| **Illustration** | **none** | **0 KB** | — | all procedural `Canvas` painting in `lib/` |
| Icons | Material Icons font | tree-shaken to 13 KB | TTF | Material Icons (Apache-2.0) |
| Launcher icons | generated by `tools/make_launcher_icons.py` | PNG per density | PNG | original |

Total `assets/` = **1.65 MiB** (1,728,478 bytes across 11 files), of which 960 KB is fonts and 689 KB is audio. The illustration budget for the entire visual transformation is therefore **not an asset-download problem** — it is an authoring-and-code problem.

**What the mandate's asset categories would need to live in**
`characters/`, `avatar components/`, `environments/`, `story illustrations/`, `UI elements/`, `animation frames/`, `sound effects/`, `opening sequence/`. Today only `fonts/`, `stories/` and `audio/` exist; the other seven categories are currently *code*, not files. §4 of the toolchain review decides whether they stay code (recommended) or become files.

---

## 6. Animation and redraw audit

### 6.1 Continuous mechanisms (complete list)

| Mechanism | File · line | Cadence | Forever? | Disposed? | Reduced-motion aware? |
|---|---|---|---|---|---|
| Avatar idle (`AnimationController.repeat()`) | `avatar_painter.dart:1505-1508` | 5.2 s cycle at 60 fps | Yes, while `animate: true` | Yes (1510, 1517) | Yes (1488-1493) |
| Map ticker (`Timer.periodic` + `ValueNotifier`) | `adventure_map_view.dart:55` | 83 ms (~12 fps) | Yes, while mounted | Yes (63-64) | Yes (49-53) |
| Reward hero | `reward_hero.dart:18` | 1500 ms one-shot | No | Yes (34) | Yes (23-26) |
| Page turn (`AnimatedSwitcher` + `FadeTransition`) | `story_reader_screen.dart:258-267` | 220 ms | No | framework | Yes (259) |
| Tile selection (`AnimatedContainer`) | `avatar_screen.dart:441` | 160 ms | No | framework | **No** |
| Diagnostics sampling | `diagnostics_service.dart:35,54` | per frame, only while the overlay is on | Yes, while enabled | n/a (singleton) | No |
| `CircularProgressIndicator` | `game_screen.dart:131` | frame rate | While visible | framework | No |

### 6.2 Asset decoding

There are **zero** `Image.asset`, `Image.network`, `decodeImageFromList` or `instantiateImageCodec` calls in `lib/`. Nothing is decoded at runtime, so there is no repeated-decode problem, no image cache to manage and no texture memory to budget. The flip side is that *every* visual improvement must come from code or from newly authored files.

### 6.3 Expensive primitives actually used

| Primitive | Where | Cost note |
|---|---|---|
| `MaskFilter.blur(BlurStyle.normal, 12)` | `adventure_map_view.dart:293-295` | A real Gaussian blur, re-executed on **every** 12 fps repaint of the full-screen marker layer. The single most expensive primitive in the app. |
| `FadeTransition` | `story_reader_screen.dart:261` | Flutter's opacity path allocates an offscreen layer (`saveLayer`) the size of the story card for the 220 ms page turn, with no `RepaintBoundary` separating it from the painted backdrop. |
| `ClipRRect` | `game_shell.dart:70`, `story_reader_screen.dart:225`, `progress_screen.dart:133`, `illustration_view.dart:18` | Anti-aliased clip — cheap, but it also forces a layer on some backends. |
| `Opacity` / `BackdropFilter` / `ShaderMask` / `ImageFilter` widgets | **none in `lib/`** | Confirmed absent. |
| explicit `Canvas.saveLayer` | **none in `lib/`** | Confirmed absent. |

### 6.4 Pointable code-level defects

1. **The map's 12 fps full-screen repaint runs under the entire journey.** `story_list_screen.dart:39` pushes `/intro`; `/intro`, `/activity`, `/game` and `/result` use `pushReplacementNamed`, so `/stories` is never popped and `dispose()` never runs. The map keeps repainting a full-screen `CustomPaint` with a blur filter while the child is reading, answering and playing. **Fix: pause the ticker when the route is not current** (`RouteAware` / `ModalRoute.of(context)?.isCurrent`), or move the map to a `TickerMode`-gated child.
2. **Two `AvatarPainter` instances are constructed inside `paint()`** (`adventure_map_view.dart:387,392`) — re-allocated and re-drawn on every 12 fps tick.
3. **A scalar tick invalidates the whole marker layer.** One `ValueNotifier<double>` drives a `Positioned.fill` `CustomPaint` (lines 82-97).
4. **The whole app rebuilds on every state change.** `app.dart:32-34` wraps the entire `MaterialApp` in `AnimatedBuilder(animation: state)`, and `LearningState.noteVocabulary()` calls `notifyListeners()` on **every word tap** (`learning_state.dart:412`). Each rebuild also re-creates `ThemeData` (`app.dart:37` → `q_tales_theme.dart:4`).
5. **The reader allocates one `TapGestureRecognizer` per word on every build** and disposes the previous set (`story_reader_screen.dart:169-183`) — a per-build allocation/disposal side effect, multiplied by the app-wide rebuild in (4).
6. **The avatar subtree is rebuilt every frame.** `avatar_painter.dart:1541-1556` recreates `RepaintBoundary → SizedBox → CustomPaint → AvatarPainter` on each of the 60 fps frames instead of mutating the painter's parameters.
7. **`RewardHero` allocates `Paint()` objects and `Random(3)` inside `paint()`** (`reward_hero.dart:61,88,92,99,103`) — ~90 frames of garbage per celebration.
8. **The `AnimatedContainer` on the avatar tiles ignores reduced motion** (`avatar_screen.dart:441`), unlike the reader and the map.
9. **`profile_screen.dart:88` creates a `TextEditingController` that is never disposed.**
10. **`StoryCardPainter.shouldRepaint` ignores `tints`** (`game_art.dart:76`) — latent, currently unreachable.

### 6.5 Motion system

There is **no** motion system. Durations in use: 83 ms, 160 ms, 200 ms, 220 ms, 350 ms, 1500 ms, 5200 ms. Curves in use: `easeOut`, `easeOutBack`, plus Material defaults. Button feedback is the framework default everywhere. Modal entrances are the framework default (`AlertDialog` / `showModalBottomSheet`). Nothing is coordinated.

### 6.6 The rendering backends the art has to satisfy

Two verified platform facts (2026-10-21) that constrain how new illustrations must be painted:

**Android ships two 2D engines.** Impeller has been the default renderer on Android since Flutter 3.27, but only from **API 29+**; on **API 24–28** it falls back to legacy OpenGL/Skia. This project has `minSdk 24`, so the same painter code will be rasterised by **two different engines** across the school fleet. Flutter publishes no enumerated low-end caveat list (official guidance: file an issue), so this is a constraint rather than a blocker — but gradients, blurs and alpha can differ subtly between the paths, so the visual regression pass must cover one API 24/25 device *and* one API 29+ device, and the art should prefer flat fills and hard edges over shader-heavy effects wherever the design allows.

**Web renderer defaults have changed.** In Flutter 3.41.8 `flutter build web --help` no longer exposes `--web-renderer` (verified locally): the tool now defines exactly two modes, `canvaskit` (default for JS builds, ≈ +1.5 MB wasm) and `skwasm` (`--wasm` builds, ≈ +1.1 MB, worker-thread rendering where SharedArrayBuffer allows). The HTML renderer is gone. The review build therefore stays `flutter build web`, and — because this app is `CustomPainter`-heavy — "identical drawing semantics across CanvasKit and skwasm" is treated as a working assumption to verify empirically, not a fact to assert.

---

## 7. Accessibility surface of the visuals

Already good and must be preserved:
- 48–64 px touch targets on the map (64×64 semantics boxes), tiles and buttons.
- Screen-reader labels on map markers, journey steps, vocabulary chips and the option tiles.
- Reduced motion honoured in the map, the reward hero, the avatar idle and the reader page turn.
- In-app text size multiplies with the system scale; the app never cancels a system accessibility setting.
- `MediaQuery.disableAnimations` is read in 4 places.

Gaps:
- `AnimatedContainer` (avatar tiles) and the game spinner ignore reduced motion.
- The journey strip's step labels are **9 px** uppercase — below comfortable size for a 9–10 year old, and they are the primary "where am I?" readout.
- No contrast audit has been run on the painted surfaces (the map's `0xFF8FCB7C` meadow against a `0xFFFFFDF6` card, for example, is a light-on-light pairing that only works because of the vignette).
- Emoji used as illustrations (`📖 🧩 🎮 🌟 ⭐`) are announced by screen readers as their names, which is worse than a painted icon with a proper label.

### 7.1 Measured contrast of the current visual language

WCAG 2.1 contrast ratios computed from the actual literals in `lib/` (script, not estimate):

| Pair | Ratio | Result | Where |
|---|---:|---|---|
| black on the cream card | 20.97 | AAA | all reading surfaces |
| `#2E5266` ink on parchment | 7.78 | AAA | headings |
| white on `#2B6F6F` teal | 5.82 | AA | primary buttons |
| `#3A6B8A` on parchment | 5.36 | AA | journey strip, active step |
| `#6B6250` on scaffold | 5.31 | AA | hint text |
| `#444444` padlock on meadow | 5.10 | AA | locked markers |
| white on `#3A7CA5` | 4.56 | AA | blue chips |
| `#7C7C74` on parchment | 3.92 | AA-large | disabled text |
| white on `#4C9A6A` | 3.42 | AA-large | "done" fills |
| white on `#E76F51` | 3.09 | AA-large | coral accents |
| **`#8FCB7C` meadow vs `#FFFDF6` card** | **1.88** | **FAIL** | map + cream card separation relies on the vignette, not on contrast |
| **`#F7F0E2` scaffold vs `#FFFDF6` card** | **1.11** | **FAIL** | cards have no visible edge on the scaffold |
| **white on `#E9C46A` gold badge** | **1.67** | **FAIL** | reward stars (decorative only — must never carry text) |
| **`#D8CFB8` journey label on parchment** | **1.45** | **FAIL** | the journey strip's inactive step label and its connector |

Four real failures, all in the *visual* layer rather than the text layer: the map/card separation, the card edge, and — most importantly — the journey strip's inactive label, which is the one element that tells a child where they are in the journey.

---

## 8. Prioritised findings

### P0 — the visual identity is not yet a system
1. No design tokens (143 ad-hoc colours, no semantic roles for complete / current / locked / correct / incorrect).
2. No shared components (buttons, cards, modals, tiles, level markers, badges, progress) — each screen reinvents them.
3. Every feedback surface is a stock `AlertDialog`; the vocabulary modal — the most used modal in the app — is unstyled.
4. The opening is a splash screen, not a storybook opening.

### P1 — the highest-traffic screens are flat
5. `/pair` shows no avatar at all (the profile already stores one).
6. `/settings`, `/diagnostics`, `/games`, `/progress` are ~100 % stock Material.
7. Two of eight mini-games have no custom art (`word_quest`, `story_path`); the maze has no walls; the clue cards are text placeholders.
8. `PropPainter`'s grey-disc fallback makes 3 of 5 Reading Hunt options blank.
9. The result hero medallion has no score in it; skill chips show raw keys.

### P1 — the Adventure Map is flat
10. No cast shadows on platforms; no foreground layer; no parallax; one tree shape for 46 props; no bridge; no per-environment scenery.
11. The quest card is text-only.
12. The map's level states are communicated by a ring colour and a padlock rather than by a designed language.

### P2 — motion and polish
13. Map ticker runs under the whole journey (§6.4-1).
14. App-wide rebuild on every word tap; theme rebuilt each time.
15. Reader allocates recognisers per build; avatar subtree rebuilt per frame.
16. No motion tokens; reduced-motion not honoured in two places.
17. Undisposed `TextEditingController` in the profile screen.
18. Journey strip labels at 9 px; emoji used as illustrations.
19. Developer `placeholder_note` visible to end users on the story intro screen.
20. Raw ids shown to users: library title `"3. …"`, progress disc numbers, `boy`/`girl` gender, result skill keys.

### 7.2 Baseline evidence captured for this round

Real screenshots of the **current** app at a small phone size (360×640, 2× scale), so the transformation can be compared like for like:

| File | Shows |
|---|---|
| `review/screenshots/b1x_welcome_360.png` | Welcome screen at 360×640 — cream card on the static painted backdrop, plain `ElevatedButton`, no opening sequence |
| `review/screenshots/b1y_pair_setup_360.png` | Pair setup at 360×640 — two default Material cards, no avatar, no illustration, a dropdown for gender |

---

## 9. Open questions for the client

1. **Reference fidelity.** Should the new screens follow the supplied mockup's bright yellow/green palette, or the app's existing teal/forest palette with the mockup's *depth and composition* borrowed? (The mandate lists both: sky blue + forest green + cream + gold + teal, which is closer to the current palette than to the mockup's yellow.)
2. **Avatar direction.** The avatar POC (code-drawn 2.5D vector) is built and awaiting approval. The mandate also asks for Blender-authored modular characters pre-rendered to 2D. These are different art directions: should Blender become the *source* for the character (replacing the vector renderer), or complement it for scenes/props only?
3. **Scope of "every word tappable".** Keeping every word tappable is the shipped behaviour and drives the per-tap app-wide rebuild (§6.4-4). Tightening that rebuild is safe; removing the feature is not on the table.
4. **Illustrations vs placeholders.** Stories 2–8 are content placeholders. Should the visual work for those environments be built now (so the content can arrive later), or only for the eight environments in the reference?
5. **Device testing.** Physical Android numbers (Phase 7) need a phone and about 20 minutes of the client's time; the visual work will be judged on Chrome until then.

---

## 10. Guarantees this audit commits to

- No educational logic, story content, scoring, progression, reward or learner data changes in the visual round.
- The save format and its migration/quarantine path are untouched.
- The READ → ACTIVITIES → GAME → RESULT order is untouched.
- Offline-first is preserved: no runtime asset downloads, no network calls.
- AppDev_v2 is never written to.
- No release APK is produced without explicit authorisation.
- Every visual claim in the final report is backed by a screenshot of the running app or a source citation — never by a mock-up.
