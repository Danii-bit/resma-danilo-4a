# Content Readiness Report — Q-Tales eight-session reading journey

**Date:** 2026-10-24
**Superseded:** 2026-11-04 — all eight sessions now carry the client's
`Session-1-8.docx` content and audit clean. See
`review/FINAL_ACCEPTANCE_REPORT_SESSIONS_1-8.md`. The sections below are kept as
the historical readiness record for sessions 4–8.
**Scope:** what session content exists inside `AppDev_v3` today, which pieces are
verbatim client material, which pieces are app-written, and exactly what the
client still needs to supply so sessions 4–8 can open for real.

Every statement below was checked against the files in this repository today;
nothing is guessed.

---

## 1. Where the source material lives

| Document | Verbatim copies in this repo | Used by |
|---|---|---|
| `Session-Flow-1-8.docx` (session flow, sessions 1–8) | `review/session_flow_extracted.txt` | Session metadata: competency, LEARN title, SIMULATE labels, game names, question counts |
| `Session 1.docx` ("A Loving Family") | `review/source_content/Session_1.txt` | Session 1 full content |
| `Session 2.docx` ("The Helpful Neighbors") | `review/source_content/Session_2.txt` | Session 2 full content |
| `Session 3.docx` ("A Sunday Visit") | `review/source_content/Session_3.txt` | Session 3 full content |
| Session 4–8 stories (`Session 4.docx` … `Session 8.docx`) | **not supplied** | nothing to transcribe yet |

`tools/build_sessions.py` transcribes the four supplied documents into
`assets/sessions/session_01.json` … `session_08.json`. Question counts, competencies,
SIMULATE labels, designated games and required scores are taken from the flow
document itself.

Additionally, story id 9, **"The Whispering River"**
(`assets/stories/story_09_whispering_river.json`), is the extra-practice story
carried over verbatim from the AppDev_v2 prototype data. It is ready and
playable, but it is not one of the eight-session flow's own stories.

---

## 2. Status of the eight sessions

| Session | Title | Questions (flow doc) | SIMULATE | DESIGNATED GAME | Content status |
|---|---|---:|---|---|---|
| 1 | A Loving Family | 5 | main idea/detail · complete sentence · explain the word | Build the Main Idea | **ready** — verbatim from Session 1.docx |
| 2 | The Helpful Neighbors | 6 | meaning · detail · main idea · conclusion | Word Search | **ready** — verbatim from Session 2.docx |
| 3 | A Sunday Visit | 6 | arrange events · first/after/last · importance | Put the Pictures in Order | **ready** — verbatim from Session 3.docx |
| 4 | The Helpful Classmates | 5 | find the context clue · main idea/detail · reread and select | Word Hunt | **awaiting_source** |
| 5 | Our School Garden | 5 | garden steps in order · match vocabulary · supporting detail | Grow the Word Garden | **awaiting_source** |
| 6 | The Safe Road | 5 | arrange the sentence · complete the sentence · action with purpose | Tap to Make a Sentence | **awaiting_source** |
| 7 | Helping Our Barangay | 5 | person ↔ action · supporting detail · vocabulary in context | Barangay Mission Board | **awaiting_source** |
| 8 | Learning About Our Place | 5 | main idea + details · relevant detail · vocabulary sentence · conclusion | The Story Treasure Quest | **awaiting_source** |

For sessions 4–8 the app already holds (from the flow document): title, map
position/note, environment, competency, LEARN title and intro, the sanctioned
SIMULATE activity labels, the designated game, and the required 80 % score.
Everything else is intentionally empty.

---

## 3. What is verbatim client material (sessions 1–3)

Checked line by line against `review/source_content/Session_*.txt`:

- **Reader passages** — every page text is the story paragraphs of the docx,
  split only at the client's own paragraph boundaries.
- **LEARN bodies** — the "main idea is what a story is mostly about…" and
  sequence wording, plus intro sentences, are the docx's own text.
- **Target vocabulary** — all five meanings/translations per session
  (arranged, watered, cooperation, household, responsibility; elderly,
  kindness, community, assisted, carried; respect, visitor, politely,
  quietly, guided) are verbatim, including Filipino and Cebuano words.
- **EXPLORE question prompts and correct answers** — all 5 + 6 + 6 = 17
  questions match the docx ("Who arranged the plates? → Maria Gleen", etc.).
- **SIMULATE items** — the docx's own statements, sentence frames, answers
  and correct orders (e.g. "Complete the Sentence" answers arranged/watered/
  cooperation; the session 2 practice tasks; the session 3 four events and
  their B–C–D–A order).
- **Session 1 game (Build the Main Idea)** — all five game questions and
  **both distractors of every choice** are verbatim from the docx's game
  section; this game block contains no app-written text at all.
- **Session 2 game (Word Search)** — the five target words and their meanings
  are verbatim. (The letter-grid filler letters are generated mechanically by
  the app; they are not reading content.)
- **Session 3 game (Picture Order)** — all four picture cards and the correct
  sequence are the docx's Picture A–D list verbatim.

The EXPLORE question counts follow the flow document exactly: 5, 6, 6,
5, 5, 5, 5, 5 — enforced by `test/session_content_test.dart`.

---

## 4. Distractor provenance (the part the client's documents never wrote)

The client documents specify every question **prompt and correct answer**,
but for most items they do **not** write out the wrong answer choices.
Those wrong choices had to come from somewhere; they fall into three
categories, and the app needs the client's review sign-off on category C.

### A. Verbatim client text (appeared in the docx elsewhere)

Wrong choices were taken from existing client material, without new wording.
Examples: session 1 explore q1/q2/q5 reuse the doc's own game-section choice
sets; session 1 explore q3 reuses two story sentences; session 2 explore q2
reuses the doc's "books"/"flowers" distractors; session 2/3 items reuse the
docs' own SIMULATE distractors and character names.

### B. App-composed from client text only

The words are all the client's own (story characters, story actions,
vocabulary meanings); the set itself was assembled by the app, e.g. turning
"Andrei Juhneil placed the bags on the table" into the wrong choice
"She placed the bags on the table.", or offering the doc's other character
names as choices. No new wording was coined.

### C. App-written wrong choices (new wording — needs client review)

These strings exist in no client document. They were written by the app to be
obviously wrong for a Grade 4 reader, and to be factually *not* supported by
the story. Where the client's answer key differs, the correct answer always
wins — these are choices to be rejected, never teaching content.

| Session | Item | App-written distractors |
|---|---|---|
| 2 | explore q6 (lesson) | "We should keep to ourselves and not talk to anyone." · "We should hurry home before the sun goes down." |
| 2 | game q2 (kindness meaning) | "Being careless" · "Leaving a task unfinished" |
| 2 | game q5 (lesson) | "Heavy bags are easy to carry alone." · "We should not speak to our neighbours." |
| 3 | explore q1 (where did they go) | "They went to the market." · "They went to the river." |
| 3 | explore q3 (what they saw) | "A basket of vegetables." · "A boat on the river." |
| 3 | explore q5 (after helping) | "The children left the church." · "Sweet spoke loudly." |
| 3 | explore q6 (lesson) | "We should always run inside the church." · "We should never speak to older people." |
| 3 | SIMULATE "why arrange events" | "It makes the story longer." · "It is not important at all." |
| 3 | game q3 (what Meldred did) | "Meldred opened the church gate." · "Meldred went home." |
| 3 | game q4 (after the help) | "The children left the church." · "Sweet spoke loudly." |
| 3 | game q5 (lesson) | "We should always run inside the church." · "We should never speak to older people." |

That is **22 app-written distractor strings**, all in sessions 2–3, all
attached to items whose prompts and correct answers are client-authored.
Three notes for honesty:

1. Session 3's "They went to the market." echoes a distractor that *does*
   appear in the session **2** document — it is app-written for session 3's
   content.
2. Session 2 game q2's two distractors re-purpose earlier client wording:
   "Being careless" bends the session **2** doc's own conclusion distractor
   ("They are careless."), and "Leaving a task unfinished" borrows phrasing
   from the session **1** document's game distractors. Both strings as written
   appear in no client document, so they count as app-written.
3. Session 1 needs no distractor review at all: its game questions carry the
   client's own distractors, and its explore/simulate wrong choices are all
   category A or B.

**Requested from the client:** review the sign-off of the 22 strings above (or
supply preferred replacement distractors). The app can swap them without any
code change — they live in `tools/build_sessions.py` / `assets/sessions/*.json`.

---

## 5. What sessions 4–8 need — the exact supply list

Each pending session needs the same pieces as sessions 1–3, in Story text.
For session **N** the client should supply a document (docx is fine — the app
team transcribes and adds it to `tools/build_sessions.py`), containing:

| # | Piece | Fills which JSON field | Shape / notes |
|---|---|---|---|
| 1 | **Story passage** | `pages` | One entry per client paragraph: `{illustration, text}`. No rewriting; paragraphs are transcribed as written. |
| 2 | **5 EXPLORE comprehension questions** | `explore_questions` | Each: prompt, **correct answer written out**, optional wrong choices, optional one-line explanation. Prompt count 5 is enforced by tests. |
| 3 | **LEARN body** | `learn_body` | The teaching paragraphs for the session's competency (the LEARN title and intro are already set from the flow doc). |
| 4 | **Target vocabulary** | `vocabulary`, `word_help` | Per word: meaning, example sentence, Filipino translation, Cebuano translation. |
| 5 | **Three SIMULATE activities** with answers | `activities` | Must cover the session's sanctioned labels (column SIMULATE in the table above). Full wrong-choice sets are welcome but not required. |
| 6 | **Designated game content** with answer keys | `game_content` | Contract per game follows. |

### Per-game content contracts (all under the session's `game_content`)

Ready-session questions (where applicable) use the same question shape as
EXPLORE: `prompt`, `choices[]`, `answer` (index into choices), `skill`,
`explanation`.

| Game block key | Content |
|---|---|
| `word_hunt` (session 4) | `title`, `intro`, and a `words` list — each `{id, word, meaning, clue, options}` where `options` are the wrong meanings shown on the word's answer list. Optional post-game `questions`. |
| `word_garden` (session 5) | `title`, `intro`, and an `items` list — each `{id, word, prompt, clue, choices, answer}` for "which action grows this word". Optional post-game `questions`. |
| `sentence_builder` (session 6) | `title`, and a `sentences` list — each `{id, words, answer, meaning}` where `words` are the shuffled tiles' words, `answer` is the correct sentence (word order is compared case-insensitively), `meaning` is shown. Optional `extra_words`. Optional post-game `questions`. |
| `mission_board` (session 7) | `title`, `intro`, and a `missions` list — each `{id, task, person, actions, answer, explanation}` where `actions` are the action options and `answer` the correct index. Optional detail focus (`detail`). Optional post-game `questions`. |
| `treasure_quest` (session 8) | `title`, `intro`, and a `stops` list — each `{id, prompt, place, choices, answer}`; every stop may also carry an `explanation`. Optional post-game `questions`. |

**Rule the delivery must respect:** games and activities are playable only
when their answer key is explicit — every `choices`-style item needs a correct
answer index written by the client. `test/session_content_test.dart` refuses a
session whose questions lack a valid answer key, and the app shows the honest
"content not ready" screen rather than a broken activity if a key is missing.

---

## 6. What the app shows until then (no invented content)

Sessions 4–8 are registered and visible on the Adventure Map with their own
names and positions, but:

- their reader opens with the session title and the honest note (from
  `content_note`): *"The story passage, the 5 comprehension questions and
  their answer key for this session have not been supplied yet…"* plus a Back
  button — no placeholder paragraphs are fabricated;
- their ACTIVITIES host shows the same honest note instead of empty practice;
- their PLAY cards stay locked using the existing `hasGameContent` check
  (there is no generic fallback game — the session's designated game opens
  only when real game content exists);
- they cannot be completed, so they never produce learner progress records;
  the 80 % progression rule is unchanged, and nothing in the eight-session
  journey is scored against invented answers.

## 7. How sessions 4–8 flip to ready

1. Client supplies the five documents (or text in any form).
2. The app team transcribes them into the per-session dicts inside
   `tools/build_sessions.py` — same process as sessions 1–3; question counts
   must stay 5, 5, 5, 5, 5.
3. `python tools\build_sessions.py` regenerates `assets/sessions/*.json` with
   `content_status: "ready"`, `pages`, `explore_questions`, `vocabulary`,
   `word_help`, `learn_body`, `activities`, `game_content` filled.
4. `flutter test` verifies counts, answer keys and the flow (the same checks
   that currently pass for sessions 1–3), and the reader/activities/games
   open without code changes.

## 8. Current verification evidence

- `flutter analyze`: **No issues found** (2026-10-24).
- `flutter test`: **196 tests, all passing** (2026-10-24), including:
  - session content tests (counts 5/6/6 for the ready sessions, answer-key
    validation, awaiting_source shape for sessions 4–8),
  - session flow tests (READ→ACTIVITIES→GAME→RESULT wiring, pending-note
    screens, the fixed session-game route),
  - game mechanics tests for all six distinct game mechanics used so far
    (main idea board, word search, picture order, word garden, sentence
    builder, mission board, treasure quest — selection, feedback, retry,
    completion and score behaviour on synthetic and real content),
  - save/progress, reader, word-help, visual and accessibility suites.
- No physical Android device was connected during the final run
  (`adb devices` empty), so on-device USB verification remains open — see
  `planning/USB_TESTING_GUIDE.md` for the exact workflow.
