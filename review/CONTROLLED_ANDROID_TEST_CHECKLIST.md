# Controlled Android Test Checklist — Q-Tales AppDev_v3

**Status:** Checklist only. No device connected, no APK built, no release work performed. Sessions 1–3 are required for all checks; checks marked (8-session) additionally require Sessions 4–8 content.

## A. Launch and navigation

- [ ] App launches cold from a fresh install; welcome screen renders.
- [ ] Pair setup creates two learners; avatar customization saves.
- [ ] Adventure Map loads; only story 1 is unlocked on a fresh save.
- [ ] Library, Games, Progress, Profile, Settings, How to Play are reachable from the map.
- [ ] Hub navigation (LEARN / EXPLORE / SIMULATE / PLAY / RESULTS strip) shows the correct step on each screen.
- [ ] Locked stories cannot be opened from the map.
- [ ] Back navigation returns to the expected screen without data loss.

## B. LEARN → EXPLORE → SIMULATE → PLAY → RESULTS (Sessions 1–3)

- [ ] Story intro "Start Reading" is gated by content readiness.
- [ ] Reader pages swipe and the "Next"/"Previous" buttons work.
- [ ] Word help opens, shows meaning/Cebuano/example, and speaks.
- [ ] Story check (EXPLORE) shows all questions; finishing all is required before "Take Activities".
- [ ] Activities walk from index 0 to the end, saving each answer immediately.
- [ ] Stopping mid-walk and reopening preserves answers.
- [ ] Game opens only when `hasGameContent` is true; pending sessions skip to result.
- [ ] Result screen shows passed/score/best/unlocked_next and the "See My Story Result" button after the game.

## C. Correct and incorrect answers

- [ ] Correct answers show positive feedback ("Great Job!", "Well read!", "Task complete!") and advance.
- [ ] Incorrect answers show "Almost!"/"Not quite" and allow retry; wrong answers are filed once.
- [ ] Shuffled options: tapping the correct option by text is always judged correct (Sessions 1–3).
- [ ] Match activities require all pairs correct before advancing.
- [ ] Ordering activities reject wrong order and can be fixed.

## D. Scoring and the 80% progression threshold

- [ ] 4/5 correct (80%) passes and unlocks the next session.
- [ ] 3/5 (60%) does not unlock.
- [ ] Score displays as `correct/total` and never exceeds 1.0.
- [ ] Replaying a passed session does not farm stars, coins, or badges.
- [ ] Duplicate completion events do not duplicate rewards or corrupt progression.

## E. Individual learner progress and persistence

- [ ] Learner A and B keep independent best scores and completion on the same session.
- [ ] Switching learners mid-story does not re-file work to the wrong learner.
- [ ] Closing and reopening the app preserves both learners' records and the shared unlock.
- [ ] A rename in pair setup keeps history.
- [ ] An unattempted activity shows "Not attempted yet", not 0% or 100%.

## F. Practice versus official attempts

- [ ] Games-hub challenge cards open a single activity with a "Practice - ..." title and a "Practice complete" dialog.
- [ ] Practice answers feed analytics but do not change best score, completion, unlock, rewards, or history.
- [ ] The official walk (reader -> activities) is the only path that calls `recordAttempt`.
- [ ] Starting, restarting, or navigating back from a game does not grant session completion.

## G. Offline behavior

- [ ] Airplane mode: app launches, stories/activities/games play, answers save, results show.
- [ ] No network calls are attempted (no internet permission expected).
- [ ] Audio and music work offline.

## H. Screen responsiveness and touch interactions

- [ ] 360x640 and tablet widths: no overflow, readable text, tappable targets.
- [ ] Reduced motion: animations disabled, screens still usable.
- [ ] Touch targets are large enough for a child's finger.
- [ ] No frame drops or jank on the reader, activities, and games.

## I. Pending Sessions 4–8 (unavailable for official assessment)

- [ ] Sessions 4–8 show honest pending notes in the reader, activities, and games hub.
- [ ] PLAY is locked ("Not available for this story yet") for Sessions 4–8.
- [ ] No invented content appears anywhere.
- [ ] No practice or game action on a pending session can unlock the next session or record an official attempt.
- [ ] Unknown game IDs show "This game is not available" with a Back button (not Story Match).

## J. Error handling and recovery

- [ ] Unknown game id shows an unavailable state, no crash.
- [ ] Damaged save is refused with an explanation.
- [ ] Empty activity list shows an empty state, no crash.
- [ ] Back navigation from a game does not grant session completion.
- [ ] App recovers gracefully from an interrupted activity walk.

## Scope note

- Checks in sections A–H can be completed using Sessions 1–3.
- Checks in section I require Sessions 4–8 content (or confirm they remain pending).
- Full eight-session coverage of sections B–D requires Sessions 4–8 content to be supplied first.
- This checklist is for a future authorized test only. No device has been connected and no APK has been built.