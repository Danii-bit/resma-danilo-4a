# Client Decision Brief — Q-Tales AppDev_v3

**Prepared:** 2026-10-25 · **Status:** For project-owner review. No client contact has been made.

## Purpose

Q-Tales AppDev_v3 is functionally complete for its implemented scope: formatting and static analysis are clean, 219/219 automated tests pass, and Sessions 1–3 are fully playable with authentic client content and verified answer keys. Sessions 4–8 are registered with correct titles, competencies, question counts, and assigned games, but contain no authentic educational content and are honestly marked as awaiting source, with their PLAY games locked.

Before any further implementation, deployment, or release work, the project owner must obtain explicit answers to the following five questions.

## Questions for the client / project owner

1. **Milestone scope.** Is the next required milestone a complete eight-session app, or is an initial three-session milestone acceptable?
   - If three sessions are acceptable, Sessions 4–8 can remain honestly marked as awaiting content and the app can be device-tested and released as a partial build.
   - If eight sessions are required, all five missing sessions must be supplied first.

2. **Content supply date.** If all eight sessions are required, when will the client supply `Session 4.docx` through `Session 8.docx` (in the same format as `Session 1/2/3.docx`)?
   - Required per session: LEARN body + 5 vocabulary words (meanings and examples); EXPLORE story passage + 5 questions with correct answers, explanations, and distractors; SIMULATE activity items for the specified activity types; PLAY game content for the designated game.
   - No authentic material for Sessions 4–8 exists anywhere in the project or related folders today.

3. **Delivery / acceptance date.** What is the expected delivery or acceptance date? No deadline is recorded in any project document (planning, decision log, or audit reports).

4. **Android device testing authorization.** Is Android device testing authorized now, subject to the existing project restrictions (no APK install without authorization, no release build)?
   - Device testing can exercise Sessions 1–3 fully; Sessions 4–8 will only show pending/unavailable states.

5. **Release-mode APK authorization.** Is a release-mode APK authorized, or should the project remain in its current state until separately approved?
   - The only recorded authorization (decision D-077) covers a debug-signed release APK for the client's own device. No release keystore or store-distribution authorization exists.

## Non-negotiable constraint

The app **cannot be considered educationally complete for all eight sessions** until the missing authentic content is supplied or the client explicitly authorizes a different content plan. No content may be invented, adapted from Sessions 1–3, or copied from placeholders to fill the gap. Games may be mechanically complete without their session being educationally complete; those two statuses must remain separate.

## Supporting evidence

- `planning/CONTENT_READINESS_REPORT.md` — content supply list and pending states.
- `review/FINAL_AUDIT_REPORT_SESSION_FLOW.md` (Phase 3/4 sections) — discovery result and client-content requirements matrix.
- `planning/DECISION_LOG.md` D-087, D-097 — no fabrication; sessions 4–8 awaiting source.
- `planning/IMPLEMENTATION_STATUS.md` — "No release APK has been generated: that still needs explicit authorization."

## Recommended use

Review and answer the five questions above, then record the answers (and any dates) in `planning/DECISION_LOG.md` before authorizing implementation, device testing, or release work.