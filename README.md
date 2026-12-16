# Q-Tales (Flutter)

Grade 4 pair-based reading comprehension adventure, rebuilt from the verified Q-Tales (Godot) reference.

## Current status

- Phase 3 (Flutter foundation): complete
- Phase 4 (avatar/visual foundation): partial — painted adventure map, 2.5D markers, environment illustrations and reward hero done; the avatar character itself was rebuilt on 2026-10-21 as an original layered 2.5D vector renderer with a visual editor (client visual review pending, see `review/AVATAR_POC_REVIEW.md`)
- **2.5D storybook transformation (2026-10-21): implemented, client review pending** — a shared design system (`lib/ui/design/`), a rebuilt layered adventure map, a staged opening sequence, the eight mini-games restyled, and the clouds slowed from ~667 px/s to a measured 15 px/s. Evidence and the honest defect list: `review/FINAL_REPORT_VISUAL_TRANSFORMATION.md`; assets and licences: `planning/ASSET_REGISTER.md`
- Phase 5 (educational experience): complete for the eight-session curriculum — full LEARN → EXPLORE → SIMULATE → PLAY → RESULT journey, the eight designated games, Library, How to Play, Profile and Settings; on-device QA pending. Content and acceptance evidence: `review/FINAL_ACCEPTANCE_REPORT_SESSIONS_1-8.md`
- Phase 6 (persistence): mostly complete — validated saves, quarantine + backup recovery, and a Godot import adapter
- Enhancement round: text size, screen-reader labels, reduced-motion support, background music, reader word list and progress bar, teacher dashboard
- Phase 7 (performance): instrumented; device run pending
- Phase 8 (release): prepared, **not built** — see `RELEASE_CHECKLIST.md`

See `planning/IMPLEMENTATION_STATUS.md` for the exact list of implemented and remaining work.

## Run

```bash
flutter pub get
flutter run
```

## Measure it on a real phone

Settings → **Diagnostics**. Turn on "Show frame overlay", walk the whole flow, then
copy or export the numbers. Those are the figures Phase 7 needs; nothing is uploaded.

## Run in a browser (fastest way to look at it)

```bash
cd "C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3"

flutter run -d chrome          # live, with hot reload
```

No Chrome? Any browser works:

```bash
flutter run -d web-server       # prints a local URL, open it on any device on the same Wi-Fi
```

Or build the static site and serve it (this is the important part):

```bash
flutter build web               # output in build\web
python -m http.server 8080 --directory build/web
# then open http://localhost:8080
```

On Windows you can also just double-click **`serve_web.cmd`** in the project
folder: it opens the app in your browser and serves it.

> **Do not open `build\web\index.html` by double-clicking it.** Browsers block
> a web app from loading its own files over `file://` (CORS policy), so the page
> stays on the cream "Q-Tales…" screen forever. It has to be served over HTTP,
> even for local testing. Verified in Chrome on 2026-10-17.

Notes for the web build:
- Progress is saved in the browser's local storage, with the same backup and
  recovery rules as the device build.
- The app is portrait-first: use your browser's device toolbar (e.g. 390 × 844)
  to see the phone layout.
- The music starts as soon as the app opens on a phone. In a browser it
  starts with your first tap, because browsers block audio before that.
  Turn it off under Settings - Music.
- The sound effects (a tap, a chime for a right answer, a gentle sound for a
  wrong one and a reward arpeggio) are separate from the music and can be
  switched off on their own. Word pronunciation always works, whatever those
  switches say. Settings - Sound - "Try the sound" plays one of each.
- Every word a pupil can tap in a story also shows its Cebuano translation,
  with a short note. The translations are bundled with the app, so they work
  with no internet connection.
- Use Settings → Diagnostics → Copy to get measurements out of the browser.

## Run on a phone

```bash
flutter run                      # with a USB-connected Android phone
```

## Test

```bash
flutter analyze
flutter test
```

## Build (debug only)

```bash
flutter build apk --debug        # Android debug build
flutter build web                # static web build
```

Release configuration is prepared (R8, resource shrinking, app icon, launch screen)
but **no release APK has been generated** — see `RELEASE_CHECKLIST.md`.

## Structure

- `lib/models` - story, activity, avatar and result models
- `lib/games` - game registry, designated-game mapping and the eight mini-game implementations
- `lib/services` - content loading, save service with validation/quarantine, Godot import adapter, game session, sound feedback
- `lib/state` - progress, scoring, learners, rewards, persistence
- `lib/screens` - welcome, pair setup, avatars, story list, intro, reader, activities, result, games, progress, profile, settings
- `lib/ui` - storybook background, adventure map, avatar painter, environment illustrations, reward hero, painted game surfaces, journey strip, hub navigation
- `lib/theme` - visual identity
- `assets/sessions` - the eight client sessions generated by `tools/build_sessions.py`
- `assets/stories` - the extra practice story in slot 9 (prototype content from AppDev_v2), plus non-bundled archives
- `assets/audio` - the Q-Tales music loop (synthesised by `tools/make_music.py`)
  and the four interface sounds (synthesised by `tools/make_sfx.py`)
- `assets/fonts` - Baloo2 and Nunito (SIL Open Font License 1.1)
- `planning` - audit, architecture and status documents
- `tools/make_launcher_icons.py` - regenerates the launcher icon set (no third-party dependencies)
- `tools/make_music.py` - composes and synthesises the background music loop (no third-party dependencies)
- `tools/make_sfx.py` - synthesises the tap, correct, incorrect and reward
  sounds (no third-party dependencies)
- `RELEASE_CHECKLIST.md` - what remains before a shippable build

## License notes

Bundled fonts are used under the SIL Open Font License 1.1. The eight-session curriculum is transcribed from the client's `Session-1-8.docx`; the extra practice story in slot 9 is prototype content copied from the AppDev_v2 reference and remains subject to the client's legend/attribution requirements.