# LUPIN MOBILE - SESSION HISTORY

## 📚 Archived Sessions

Older session entries have been archived for token-limit hygiene. See:
- **[2026-09-19-to-10-05-history.md](history/2026-09-19-to-10-05-history.md)** — Surfaces drawer, FCM wake-ups, fleet pane parity, merge gate in the repo, logger (archived 2026-11-01)
- **[2026-09-01-to-18-history.md](history/2026-09-01-to-18-history.md)** — spoken-ask door, Quick Ask fixes, split screen, 0% means silence, the backup SDK finding (archived 2026-10-02)
- **[2026-05-21-to-08-31-history.md](history/2026-05-21-to-08-31-history.md)** — notif-client sync, focus-mode milestone, v2 cutover waves, Quick Ask push-to-talk, the backup incident (archived 2026-09-16)
- **[2026-05-06-to-11-history.md](history/2026-05-06-to-11-history.md)** — voice-persona milestone Phases 0–5 + CC-dispatch retirement sync + yes/no/neither tri-state (9 entries, May 6–11, 2026; archived 2026-08-21)
- **[2026-04-17-to-24-history.md](history/2026-04-17-to-24-history.md)** — WS hookup → TTS overlap fix (5 sessions, Apr 17-24, 2026; archived 2026-05-11)
- **[2026-04-15-to-16-history.md](history/2026-04-15-to-16-history.md)** — Tier 1-4 buildout (5 sessions, Apr 15-16, 2026)
- **[2025-07-06-to-08-17-history.md](history/2025-07-06-to-08-17-history.md)** — Initial era (7 sessions, Jul 2025 – Aug 2025; project then dormant for 8 months)

Most recent entries (2026-10-09 onward) are retained below.

---

## 2026.12.31 | Session `85f2cfe1` (Clayton): v0.2.6 merged and released, work moves to v0.2.8

- **Pull request prep** (row `39e5c600`, Rick's voice order): version 0.2.6 and the README's What's New. Lupin's number 27 merged first, then mobile's number 6 (`896ee94`). The v0.2.6 tag and release are on that commit.
- **New branch**: `wip-v0.2.8-2026.12.31-tracking-lupin`, from merged main. Rick ran the command, because the branch guard stops Claude sessions creating branches.
- **Checks**: merge gate on `3d569f3` passed (3609 passed, 2 skipped; 271 tool tests). APK 2026.12.31 build 1 is ready to deploy.
- **Scope since v0.2.3**: documentation only, namely the 9 Dec close and five wiki pages read again and re-pinned (`1d5274d`, `f642c16`).
- **Files**: `README.md`, `pubspec.yaml`, `lib/core/constants/app_constants.dart`, `src/docs/wiki/capabilities/theme-and-shared-widgets.md`, `history.md`, `TODO.md`

## 2026.12.09 | Session `8c2e0435` (Tiffany): mobile is on the full code-health stack, P0 closed

Short evening session, with no code changes and no commits besides this tracking commit.

- **P0 `e1778814` closed** on Rick's word, because the 4 Dec gate of seven green days, counted on any days, was already met.
  - Green days by job: duplicate check 9 (30 Nov to 9 Dec), librarian 8 and vector refresh 8 (1 to 9 Dec).
  - No job ran on 3 Dec, and the only failed run (a duplicate check on 8 Dec, "branch changed") sat among 12 runs that passed.
  - The day-by-day count is in row `c98d6e82`, also closed.
- **Seats**: Cheech spawned Rachel by mistake for the same rows. Rick ruled the mission is Tiffany's, and Cheech reaped her. Before the reap, Rachel closed `9ea53bc2` (vector set fresh, 3,899 rows).
- **Memento sweep**: three mementos trashed (Rachel twice, one old Tiffany), and nothing in them was still open.
- **Files**: `history.md`, `TODO.md`

## 2026.12.05 | Session `37b0ca27` (Tiffany): Background Jobs pane, emulator end-to-end tests, doc lint moved to Lupin

Seats spawned: Rachel (review), Rio and John (duplicate checks), Pocholo (doc lint); all reaped with mementos. 12 commits on mobile, pushed at the close on Rick's word.

- **Background Jobs pane replaces Scheduled Jobs** (row `32783f63`, P1; María signed off):
  - Health, switch and Run now per job (`6a1aee6`).
  - Tapping a job alert opens the pane on that job, and an alert naming a target opens its parent job (`b7bb573`, `ce5019d`).
  - Header counts every listed job as the desktop does, with reporting-off as a closing line (`79625de`). A phone-beside-desktop screenshot showed 23 against 32 and caught it.
  - Duplicate-check folds from Rio (`86941cc`). Full suite at `755ad23`: 3609 passed, 2 skipped.
- **Emulator end-to-end tests** (row `2883e984`): headless Android 35 device `lupin-35` on the server with KVM.
  - `integration_test/` plus `flutter drive` against :7999, run by `src/scripts/run-emulator-tests.sh` (`1ecd642`, `9b2dc34`).
  - First test signs in, opens Background Jobs, expands a job and saves a screenshot.
  - It builds before it boots, because Gradle and the emulator overflow the 8 GiB session cap together.
  - It moves the test APK out of the phone-deploy path.
- **Doc lint**: the vendored copy is retired for Lupin's shared code-health package (`8407ba4`, `755ad23`, row `a60a9a8e`, Pocholo). The marker baseline went from 11712 to 3637.
- **Other merges**: pre-commit gate shares one list parser (`755fc76`, John); unused `toJson` deleted on three requests (`fb1332a`, Rachel); wiki lint back to zero (`2f84cf4`).
- **Store**: two duplicate-check rows ruled (13 then 5 functions, 2 folds). Cap reset `323a8d3e` closed on Lupin `d197c9e7d`.
  - Unpark cards were lost all day, so Rick's two yeses never reached the row. Lupin bug `cfb44e86` was handed to Cheech, and Clayton is on it.
- **APK**: debug build 3 at `755ad23` (FCM).
- **Memento sweep** (20 trashed, Tiffany's kept): workers commit detached because the main checkout holds the tracking branch, and the manager cherry-picks. One optional note from a worker: in `TaskListBloc._onField`, `model: before` on failure does nothing.

## 2026.12.04 | Session `ab0ce2ad` (Tiffany): 17-row board dispatched, standard git hooks, doc-lint gate green

Seats spawned: Rachel, Rio, Clayton, John, Maya; all reaped with mementos. 8 commits on mobile, pushed at the Last Call close (Rick broadcast `78abed3c`).

- **Standard git hooks** (rows `12f94a7b` P0, `49b69487`; Clayton): `464287f`. `core.hooksPath` is unset and `tool/install-git-hooks.sh` installs Lupin's chain with the mobile gate chained in.
  - Installed in the main checkout; the branch guard refused a probe branch in the real repo.
  - The switch was held until Cheech's scope module (Lupin row `e7ae1d8e`) stopped the Lupin gate refusing record lines.
- **Lupin :8000 per-repo gate** (row `979891d5`): `a1ab10e` fixed the one real finding (Rachel); Lupin's doc lint now honours `tool/data/markdown_scope.txt`.
  - Run `ts-624fce77`: doc lint 0 findings (was 233). Run `ts-226c148e` on `464287f`: all three checks pass, reuse counted from `464287f`.
- **Client fixes**:
  - The podcast button calls `/api/approved-jobs/from-viewer` (`4228bfe`, row `b2b7743e`, John).
  - Task List clears a stale unsent mark (`76196df`, row `2fb22081`, Rio).
  - Four panes use `PaneVisibilityBinding` (`d730134`, row `697db37d`, Maya).
- **Cleanups**: three shared tool helpers (`60bdcd4`, row `50b1e55c`, Clayton); test-only `toJson` deleted on five agentic requests (`31bb5b7`, `99dc04c`, row `0e8edfd7`, Rachel).
- **APK**: debug build 2 at `99dc04c` (FCM), full suite 3544 passed, 2 skipped.
- **Missed**: Rick approved María's Background Jobs pane (row `32783f63`, P0) at 21:30, and it went unstaffed until last call. Rick ruled it starts next session.

## 2026.12.02 | Session `40079b3b` (Tiffany): failed reuse sweep, job resilience, 20 code folds, the answer forecast button, wiki lint

Seats spawned through the day: Rachel, Maya, Tiberius, Pocholo, María; all reaped with mementos. 17 commits on mobile, none pushed until Rick's word at session end.

- **The "failed" reuse sweep was a false alarm**: the server was down until 10:16. The 10:30 run then found the catch-up run's lock and left no record.
  - Lupin row `014b5287` (Tiberius) landed the fix in Lupin at `8b8c7100d`, `e159521e9` and `2895ce11b`.
  - A held lock now writes a skipped record, and a missed daily job catches up hourly.
  - Refused credentials stop the run and file one "log in again" ticket. Tickets queue while the server is down.
  - A run that holds its lock is never called silent.
- **Cron catch-up installed** (row `036a4e56`, after Rick's release): 41 of 41 job lines.
  - The arbiter and :7999 were restarted onto the new code.
  - That cleared a false "librarian silent" alert: the old code misread the catch-up line as the schedule.
- **Morning fixes**: the theme-change crash (row `34c3ad51`) and the holding-area confirm sheet (row `78337b33`), merged at `64fad97`.
  - The 422 "no speech" contract (row `f487ad9a`) and the retry timeout (row `5f5339e6`, 30 s to 240 s), merged at `e0c14e4`.
  - Maya's ten wiki rollups merged at `c07adf6`, and the long-unstaged pin re-stamps at `60203bf`.
- **Duplicate-check rulings** (rows `a65caa5b`, `71702e1f`, `ff1056e8`, `0817f69c`; Tiberius): 260 functions ruled, and 16 fold rows filed.
- **15 folds** after Rick's release:
  - `52a7439` (Tiberius): stable sort, replay stream, speech bound, tool git helpers.
  - `b97de99` (María): fleet GET, refresh race, unsent write, request toJson; `checkHealth` deleted.
  - `f5240a1` (Pocholo): notification card, confirm dialog, error banner, admin-gated settings, slide deck download.
- **Three follow-ups**: `51a116b` (12 red snack bars call `showErrorSnackBar`; the focus chat bubble uses `NotificationCardBody`) and `eb8cec5` (dead TTS and upload methods deleted).
- **Answer forecast button** (row `cd94755a`, handed over by Cheech under Rick's 24 Nov ruling): `c112a12`. "Show forecast" starts closed on every card that needs an answer, each state has its own text, and each seen report goes once. Nothing in the app read the forecast before, so it cannot answer a card.
- **Mobile wiki lint** (row `f1f3b3de`): `860de53` re-stamps and re-pins 85 pages and adds `answer-forecast`. Lint went from about 170 findings to 8, all `tool/test_*.py`, covered by held Lupin row `3fc1300d`.
- **Cheech's W2-5 receipts**: all four reuse tools stayed inside the mobile checkout after his fix and Rick's `/mcp` reconnect.
- **APK**: 2026.12.02 build 4 at `c112a12` with FCM.
- **TODO.md**: the 31 Oct to 11 Nov closes moved to `todo-archive/2026-10-31-to-11-11-todo.md` (Rick: yes).
- **Lessons**:
  - Don't bounce :7999 while a merge gate's live probe is running. It failed AC-G2 once.
  - A saved file is not a served file. Restart the servers after a Lupin change that the alert watcher reads.

## 2026.12.01 | Session `f460ed5b` (Tiffany): info notification type, trust removal, duplicate folds, cache removal, triage of Rick's promoted rows

Skeleton crew in the morning, then off. Seats spawned through the day: Clayton, Krishna, Maya, Pocholo, Tiberius; all reaped with mementos. 17 commits, none pushed until Rick's word at session end.

- **Info notification type** (row `99550511`, P0): the app sounds, speaks and shows `info` in the focus view. Merged at `30c2425`.
- **Trust screens and decision proxy removed** (row `f53ee491`, P0): the server retires `/api/proxy` in v0.2.5. Merged at `4078900` and `d7016d2` (review fixes from Clayton). Decision record R-HOME-trust-removed.
- **Duplicate folds** (row `d7d47eb3`): the 12 carried items folded, then review fixes for CoalescingRunner reentrancy and the inbox age format (`261385f`..`2fe9083`).
- **Unused cache and settings layer removed** (rows `f03debe2`, `95c2987c`): `1977bc7`, `05f0f33`, `acea076`.
- **Tests** for the live tap listener, the share sites and ConnectivityRefresh close (row `53aa5a30`): `6cd76c3`.
- **APK**: 2026.12.01 build 5 at `acea076` with FCM; Rick was told it is final for the day.
- **Rick's 13 promoted P5 rows**, all dispatched and closed except one:
  - Duplicate check, 98 functions ruled (rows `e5a7b110`, `8ec023fb`; Krishna, Pocholo): 71 distinct, 14 duplicate, 13 extend. Rick approved the fold follow-ups `7f1a3a89` and `d7ca5ae1` in the evening (see below).
  - Ten wiki-librarian rollups (Maya): 8 new pages and 8 extended, merged at `7c33574`; quick gate green.
  - Stale vector set (`82abdf75`): blocked on the running cron refresh.
- **Vector refresh alert** (row `43d7d6e8`, P5): not broken. The run waits out Lupin's purpose-line cap of 10 jobs an hour, so it takes hours. Parked to 09:00 Eastern on 2 Dec.
- **Still blocked**: code-health step 2 (row `e1778814`) waits on Cheech's 14-day cron count, chase 13 Dec.
- **Evening, after the first push at `ff3802b`**: Rick approved both fold rows and ordered a second close with a push and a backup.
  - Overlap split by amendment: only `d7ca5ae1` touched `json_fields.dart` and the unused `NotificationItem`.
  - `d7ca5ae1` (Pocholo): 7 folds at `72bc445`; two dropped because the exception types differ. The inbox clear-all and alarm-off confirmations are now bottom sheets.
  - `7f1a3a89` (Krishna): 10 folds at `fed06ee`, rebased on `72bc445`. A separate review found no change in behaviour.
  - New held bug `34c3ad51` (P4), from that review: a theme change while the fleet status or console pane is open would throw. The bug predates these folds.
  - APK 2026.12.01 build 6 at `fed06ee` with FCM.
  - Memento sweep: Pocholo left `filer_group_header.dart` on a pop-up dialog, because holding-area files were the other seat's. It is now held row `78337b33`.
- **Duplicate-check cap doubled**: Rick raised the mobile daily cap from 800 to 1600 to clear the backlog of 1,795 definitions. The change is lupin commit `d78110860`, local only. Reset row `323a8d3e` is parked to 4 Dec.
- **From the memento sweep**:
  - 13 `tool.*` packages still have no wiki page; the librarian files rollup rows for them itself.
  - Two optional folds (the doc viewer `_ErrorView`, the `_JobList` empty branch) are noted on row `53aa5a30`.
  - When a fast-forward overlaps the librarian's uncommitted wiki edits, reapply them with `git apply --3way` and resolve to the newer text.

## 2026.11.30 | Session `1b490ab0` (Tiffany): mobile app joins code health, scheduled-jobs screen, first duplicate triage

Rick asked for this by voice: the mobile app is the trial repo for extending code-reuse checking beyond Lupin. Skeleton crew was off, so three author seats were spawned (John twice, Clayton) and three read-only reader subagents were used.

- **Onboarding the mobile app to code health** (row `05b42b24`, step 8 of 10, Cheech's plan):
  - Step 2, the index check, passed: nothing was indexed outside R8, and the 7 tracked files the index lacks hold no definitions. The command is `projects-data/lupin/2026.11.29-code-health-crew-briefs/w1-8-step2-index-check.py`; Cheech committed the result into the plan.
  - Rick installed the cron lines at 19:16 and switched both mobile jobs on. The duplicate check's first cron run at 19:30 judged 807 definitions, with 2,170 left (zero expected by 3 Dec).
  - The row is blocked on the librarian's first cron run (1 Dec 10:47), with a chase at 11:15.
- **First duplicate triage** (rows `b4df0e90` and `d4f56e9a`, done): 126 findings ruled: 7 duplicate, 22 extend and 97 distinct, mostly Flutter boilerplate. Each ruling is a verdict line in `verdicts.jsonl`. Cheech added the counts to row `f25c661d` as evidence for the Dart candidate stage.
- **Scheduled Jobs screen** (row `e8e21514`, done; Rick chose "Both, with a helper"): John built it and it was merged at `6b310d7`. It is its own screen with admin-only flips and the live change event. A live check was not possible without Rick's admin login; the field names and event shape were checked against the server code instead.
- **Offline bug** (row `1463c708`, done): Clayton showed both problems were unreachable and removed the code. The connectivity fold fixed a real null crash on a fresh install. Merged at `dfcaab1`.
- **Duplicate cleanup** (row `d7d47eb3`, open): John folded 16 of 28 items, merged at `8a88bd7`. 12 carry to tomorrow, plus a reuse check on the new shared widgets.
- **APK** rebuilt three times, most recently at `8a88bd7` (2026.11.30 build 3, with FCM).
- **Mishap**: one shared spawn brief with seat 1 and seat 2 sections sent both seats to the cleanup. Clayton's three duplicate commits on `author/clayton-dupfold-2026.11.30` were not merged, and his worktree is kept until the janitor sweeps it. From now on each seat gets a brief of its own.
- **New held row**: `f03debe2` (P5), to remove the unused cache and settings layer.

## 2026.11.16 | Session `34977a92` (Tiffany): ready for the PR to main

The work came from Rick's broadcast `e499b960`, which asked what blocks a PR to main tomorrow morning. Skeleton crew was off, but no seats were spawned and no code changed.

- **Readiness**: the branch is clean and pushed, 73 commits ahead of main and 0 behind.
  - The full suite passed: 3401 tests, 2 skipped.
  - The quick merge gate passed with `--allow-ignores`.
  - The APK was built 23 s after the last client merge, `7f05939`.
- **Merge gate**:
  - The analyzer flagged `test/unit/queue/ask_spoken_stream_test.dart`, because the range changes a file that carries an ignore. That ignore is an unchanged `avoid_print` on a diagnostic line, and I allowed it.
  - I read the gate-input changes. The CI workflow edits come from Rick's CI ruling (row `23c5580e`). The AC-G2 baseline file was recaptured (rows `eb149168` and `c643b1b0`).
- **Rows**:
  - `e1778814`: moved from queued to blocked on Cheech's Phase 1 (`dbbe93a0`).
  - The Phase 2 rows (`adc98845`, `4adc2850`, `032ee125`, `4ebc3c6e`): chase moved to 20 Nov, because `dbbe93a0` waits on Rick until then.
  - Accordion row `e8e21514`: Rick chose "After the PR", and the chase is set for 18 Nov.
- **Housekeeping, nothing done**: three worktrees are merged and clean. Branch `wip-repin-notification-bloc-2026.11.09` holds one unmerged work-in-progress commit, `718a205`, which the re-pin merge appears to have replaced.

## 2026.11.14 | Session `925e1e93` (Tiffany): earbud taps work on the Pixel, status report podcast

The work came from Rick's broadcast `f31b417e` and then by voice. Skeleton crew was on until he lifted it in the afternoon; no seats were spawned, and two read-only review subagents were used. Nothing is pushed before this session end.

- **Status report**: `io/tmp/2026.11.14-tiffany-lupin-mobile-status-report.md`, made into a status-report podcast.
- **Earbud taps fixed** (rows `c643b1b0` and `bcc9cba3`, done; Rick passed 2 of 3 on build 3):
  - **Cause**: Rick ran `src/scripts/earbud-media-session-dump.sh` (`3ae7d2e`, `8f76740`) twice. Both dumps showed Android 17 sending every tap to ChatGPT's stopped voice-mode session, not to Lupin's active one.
  - Android picks the app whose player last entered "started". audioplayers never reports started, because it starts playback through `setPlaybackParams`. An outside expert's response confirmed this: `io/tmp/2026.11.14-earbud-tap-problem-statement-response.md`.
  - **Build 2** (`1fa6292`), an audioplayers silent loop, failed on the phone for that reason, and was reverted.
  - **Fix** (merge `7f05939`): the tones play through just_audio, so each beep wins the next tap. A stray play press within 300 ms of a next-track press is ignored. The tone files live in support storage, are rewritten if missing, and are written atomically.
  - **Reviews**: two independent reviews found six defects, and all were fixed with tests. They were a start-or-stop race, a leaked player, an unhandled load error, cache-dir files, a self-awaiting `whenComplete` and an AC-G2 rename.
  - The merge gate passed; its one warning was the one-line baseline rename, which I read. APKs "2026.11.14 build 1" to "build 3" were built with FCM.
  - The miss in Rick's check was a double tap that the earbuds read as a volume swipe, which never reaches apps.
- **Pocket mode** (row `3a8005c1`): dropped on Rick's yes. It needs a microphone foreground service and carries a Play policy risk.
- **Chases**: the four code-health Phase 2 rows were re-chased to 16 Nov, because Cheech's Phase 1 (`d2a18b64`) is still running its final pyramid.
- **Lessons**:
  - A media session that says "playing" does not win earbud routing. Only a player that Android logs as started does, and `dumpsys audio` shows which.
  - `whenComplete( () => map.remove( k ) )` returns the removed future, and the chain waits on itself forever. Use a block body.
  - When Rick says he doesn't want to be the tester, write the problem statement for an expert instead of building another trial.
- **Memento sweep**: Clayton's 11-09 memento was trashed unread (older than two days). Tiffany's records were kept.

## 2026.11.11 | Session `14de3771` (Tiffany): fixed-wait sweep done, wiki lint clean, public APK pulled

The work came from Rick's morning broadcast and from my board. Arnold, then Tiberius, worked as crew, and both are reaped. Nothing is pushed.

- **Fixed-wait sweep** (row `065ee0ee`, done): about 50 test files now wait on states, outcomes or fake time, not fixed delays. The new helper `waitUntil` lives in `test/unit/_helpers/drain_event_loop.dart`. Merges `af2ebfb`, `f4c7d11`, `b6a4c6e` and `76360e1`. The full suite passed 5 runs in a row in random order at `76360e1`: 3389 pass, at load 13 to 36.
- **Frozen pin** (row `df84ddae`, done): notification_bloc_test is re-pinned to `095242cc` on Rick's yes, merged `578db55`.
- **Wiki lint clean** (rows `c6722c1d`, `a549bfc5`, `dae9175b`, done): 0 stale, 0 orphan, 0 dangling. 9 pages are new and 18 were corrected against the code, merged `86eb067`.
- **Public APK pulled** (row `cbdec4ca`, done): Rick deleted the v0.2.2 release asset through the GitHub API, because gh 2.4.0 has no delete-asset. The release now has no files.
- **Code-health baseline** (row `2ee18321`, done): lupin-mobile has 3,905 definitions, about 3,515 judge calls or $837 to $1,020 for one full pass. María landed the line in the lupin plan as `6d461d66e`. The four Phase 2 rows wait for Cheech's Phase 1.
- **Lessons**:
  - A drain never fires a positive-duration timer. So swapping a fixed wait for a drain can weaken a negative check. Use `waitUntil` or fake time there, and mutation-check every bound.
  - The TTS watchdog reads `DateTime.now`, so its tests cannot run on a fake clock (Arnold).
  - A process-wide singleton leaked a hung flush into the next test under random order; release the gate in `addTearDown`.
- **Memento sweep**: 7 mementos from the last two days were summarized above, and 14 were moved to the trash. Rio's `broadcast_repository_test` flake never reproduced; today's 5 green runs agree.
- **Still blocked**: the earbud check on build 3 (rows `c643b1b0` and `bcc9cba3`) waits on Rick, and `3a8005c1` waits on it.

## 2026.11.09 | Session `21b94fbc` (Tiffany): took over Maria's 8 rows, 9 merges, CI dropped

Maria handed over the lupin-mobile rows. The crew was Krishna, Clayton, Maya, Rio and Tiberius (reviewer), all reaped with verified mementos in `io/mementos/`.

- **CI** (row `23c5580e`, dropped on Rick's ruling "I don't want CI"): commits `2be4030` and `a5c99c5`, then merges `31220ab` and `51798ad`. Rick ran both edit scripts himself, because the safety check refused them from a seat.
- **Earbud trace** `09e6ab2` (rows `c643b1b0` and `bcc9cba3`): each press, gesture and capture peak level goes to the `:7999` access log, for Rick's phone check.
- **Cache dedupe** `ad5558b` (row `f3d4fc00`, done): one CacheEvent and CacheStats family. AudioCache and `CachePolicy.audio` are deleted.
- **Merge gate unblocked** `6c0e3d4` (rows `1d674700` and `eb149168`, done): the fixture-currency test reads lupin's checked-out HEAD, and the ac-g2 baseline is recaptured.
- **Load flakes** `da3f69e` (row `df84ddae`): seven tests wait on states, event-loop turns or an injectable clock (`fcm_wake_chain.dart`). The notification_bloc_test re-pin is WIP `718a205`, with the pin step left for Rick.
- **APK**: "2026.11.09 build 3" at `da3f69e`, with FCM.
- **Found**: the public v0.2.2 APK holds only the Firebase key, with no other credentials.

## 2026.11.07 | Session `9dc7dc88` (Rachel): one-off merge of the focus-composer fix, APK build 1

Rick asked by voice for one job: `git merge --ff-only fix-focus-composer-mc-answer-d10ef810`. Krishna wrote the fix and Tiberius approved it, and Cheech handed the row over.

- **Merged** `c128a02` by fast-forward from `8c9d860`. The focus composer now sends a typed reply to a multiple-choice ask as `{"answers": {header: text}}` (row `d10ef810`, closed).
- **Suite**: 3359 pass and 1 fail. The `ask_spoken_stream` fixture-currency test also fails on `8c9d860` (row `1d674700`).
- **APK**: `build-apk-on-server.sh` with FCM; the drawer reads "2026.11.07 build 1".
- **Rows**: merge row `a3510961` is held, so a worker seat cannot close it; Cheech is sending Rick a drop. Held rows `1d674700` and `eb149168` were re-owned to Tiffany, and `c7f03ede` to Cheech.

## 2026.11.04 | Session `5988cc00` (Tiffany): v0.2.2 merged and released, next branch cut

Rick's broadcast `5abd2128` asked for the PR prep (row `41fe1e70`, P0). The crew was John, Clayton, Tiberius, Arnold and extra 1, all reaped with mementos.

- **Fixes** (each with a defect Arnold found and a failing test):
  - Quick Ask stop tap during recorder start (row `0f29b56e`), merged `2c57159`.
  - Podcast Delete with Undo (row `a51e7fd2`), merged `37c5b13`.
- **Prep**: version `0.2.2+1` with `AppConstants.appVersion`, README "What's New in v0.2.2", and TODO archived to `todo-archive/2026-09-23-to-10-20-todo.md`. These merged as `6adda41`, `85398dc` and `a3ba552`.
- **Gate**: the whole-branch run needed `--allow-analyzer-config --allow-ignores`, and older records fail the markdown check (Rick's ruling, documented in the PR). The suite came back NO_NEW_FAILURE.
- **PR #4 merged** as `ccdc8fd`. Release `v0.2.2` has `lupin-mobile-v0.2.2-debug.apk` attached. New branch `wip-v0.2.3-2026.11.04-tracking-lupin`.
- **Carried to v0.2.3**: earbud taps don't work on the phone (`c643b1b0`), and earbud capture is likely silent (`bcc9cba3`; Whisper hears "thank you"). Also step 2 `3a8005c1`, and the Firebase key restriction `cbdec4ca` (Rick's console change).
- **Lessons**:
  - On one seat, a cross-seat order to edit `lib/` was refused as untrusted, so reassign the edit instead of arguing.
  - Run `pip_drift_check.py` against `.claude/commands`. Its "version lies" are mostly project-config differences.
  - A worker on a detached HEAD must branch before the merge.
- **Memento sweep**: 10 worker mementos from 11-04 were summarized above and trashed.

## 2026.11.02 | Session `cfdbef0b` (Tiffany) — "Other" on choice asks, hands-free Quick Ask, no banner while the app is open

The work came from Rick by voice and from rows on my board. APK builds 1 to 4 were made; the last is `bd27502`, and the drawer reads "2026.11.02 build 4". Each change had an independent review, and every defect it found was fixed with a test that fails without the fix.

- **"Other" on every multiple-choice ask** (row `50ce6d46`): single- and multi-select, in the notification sheet and the focus pane. A typed answer is sent as the web client sends it. The review found that a cursor move re-ticked "Other" over a later pick; fixed. Merged `8048669`.
- **📋 view links** (row `3310b925`): the parser already keyed on the address, so tests now cover both 📋 and 📄. Merged `8048669`.
- **Quick Ask multiple choice** (row `6fd3ec4e`): Quick Ask shows the options and "Other", and answers `{"answers": ...}`. The review found that a replacing prompt reused the old one's state; the fix keys the prompt by id. Merged `63eadc5`.
- **Hands-free Quick Ask, screen on** (row `c643b1b0`, plan `src/rnd/2026.11.02-quick-ask-hands-free-earbud-taps-plan.md`): an earbud tap starts and stops recording, and a double tap sends, each with a tone.
  - The app now owns its media session: `LupinMediaHandler` on `audio_service`, replacing `just_audio_background`, which kept the press handler private.
  - The review found four defects, all fixed in `138f095`. The claim outlived the screen, and a podcast started under it couldn't be paused. The first tap could go to another app, and player errors were dropped.
  - Merged `174d54b`; the row waits on Rick's earbud check. The locked-screen step is row `3a8005c1`.
- **No system banner while the app is open** (row `66f6cf2f`, Rick's ruling): with the app in front, a notification dings and vibrates in-app. Nothing is posted to Android. The review found that two quick dings leaked audio focus and kept a podcast paused. It also found that vibrate mode got no signal. Both are fixed. Merged `bd27502`.
- **Filed for tonight**: the intermittent tap to start and stop (row `0f29b56e`), and ASR returning no transcript (row `bcc9cba3`).
- **Lessons**:
  - A TextEditingController notifies on cursor and composing changes too, so a listener must compare the text.
  - audioplayers takes audio focus on every `play()` and releases only the latest request, so stop before each play.
  - Renaming a test is a missing id to AC-G2; rename it in `test/fixtures/ac_g2_passing_baseline.json` in the same branch.
- **Memento sweep**: Sam's two 11-01 mementos (tester, row `a25f51b3`) were summarized and trashed.
  - `ws_stale_channel_test.dart` failed once in a full run and passed alone, so it may be flaky.
  - `Markdown( selectable: true )` draws no RichText; read the EditableText instead.

## 2026.11.01 | Session `6b2f0ab0` (Tiffany) — Drive podcasts on the phone, one-click approve links, download for offline

The work came from Mr. Radio's handoff and from Rick by voice. APK builds 1 to 3 were made; the last is `fefb4f4`, and the drawer reads "2026.11.01 build 3".

- **Drive podcasts list** (row `dc0dafdc`): the Podcasts screen lists every podcast in Google Drive under the phone's own. It reads them through the server endpoints `/api/podcast-drive/list` and `/stream` (lupin `269d72151`), so the phone needs no Google sign-in. A 401 goes through the token refresh. Mr. Radio confirmed that the desktop and phone podcast paths upload to the same Drive folder. Merged `478ac9b`; real-reply test `dddc6ad`.
- **Approve and view links in cards** (row `a25f51b3`): `approve ☐` approves in place and `📄` shows the row, matching both web clients. Built by a crew (Rio implemented, Krishna reviewed with two re-loops, Sam wrote 20 tests); all three were reaped with mementos. Merged `ea76434` and `b45b3aa`. Rick confirmed on the phone that the link renders.
- **Download for offline** (row `6430afac`, Rick's ask): a download button on each Drive row; on mobile data it asks first. An independent review found a double-sheet race and an unhandled connection-check error; both were fixed. Merged `fefb4f4`.
- **History archived**: 2026-09-19 to 10-05 moved to `history/2026-09-19-to-10-05-history.md`.
- **Lessons**:
  - A spinner behind an open sheet keeps `pumpAndSettle` from ever settling, so the tap guard and the spinner are now separate.
  - `spawn_sessions` already makes each seat's worktree, so a brief must not tell the implementer to add one.

## 2026.10.31 | Session `e3be888f` (Tiffany) — Explainer to podcast to playback on the phone

Rick's broadcast `ed04ca86`: row `3469e9db` (P0), coordinated with Mr. Radio. The crew was Krishna, Chloé and Tiberius, all Sonnet 5.5, all reaped with mementos. APK builds 1 to 7 were made; the last is `243aea6`.

- **Plan** `src/rnd/2026.10.31-explainer-to-podcast-phone-loop-plan.md` (`c9906e4`). Tiberius reviewed it. The afternoon explainer was added in `a12ec46`, and the earbud research in `39907c0`.
- **Player** (row `049d914a`): an app-wide player, lock-screen and earbud play/pause, and a pause while the app speaks. Merged `152146a` and `f8f5e27`.
- **Button and Play** (row `0c23edab`): a Podcast button in the doc viewer, using the server's from-viewer route, and Play on the done card. Merged `65ef6d8`.
- **Offline** (row `24a39e97`): a persistent cache, Wi-Fi prefetch, and an ask before mobile data. Merged `7aaeeaa`.
- **Rick passed the loop on the phone**, and row `3469e9db` closed.
- **Rewind** (row `807a4ed0`): back 15 seconds, with a long press to go to the start. Merged `dffeb1d`.
- **Podcasts list** (row `f13143d5`, `fe84492`), and its Surfaces entry (row `e12f5649`, `5fe702c`).
- **Bar on first Play** (row `a5c251e5`): just_audio's `play()` returns only when playback ends, so the player is no longer awaited. Merged `0cd7649` and `243aea6`.
- **Earbud research** (row `3d1bb844`): a double tap sends "next track", which does nothing on a one-item queue. A single tap works; the earlier failure was the laptop-paired buds.
- **Lessons**:
  - I merged one branch before its gate finished, and it failed; every merge after that was gated first.
  - Chloé's home card landed on the hidden Home grid. Surfaces is a separate list.

## 2026.10.20 | Session `31cd100e` (Tiffany) — Plans 1 and 2 on mobile, from zero to done

Rick's broadcast `be6e2010`: finish both plans and work with María on code reuse. Crew: Tiberius, Pocholo, Maya, Rachel and Rio, all Sonnet 5.5, all reaped with mementos.

- **Plan** `src/rnd/2026.10.20-plans-1-2-mobile-parity-plan.md` (`2cb4e0b`, status `caa2291`). Rick ruled exact lookups now, vectors later.
- **Dart index** (row `dad36ae1`): lupin's indexer, 2609 entries, two hand checks of 30 modules each.
- **Lookups** (row `55013536`): María's lupin `fc0517fc6` lets the reuse tools answer for mobile. I reviewed it, and a live `check_exists` returned Dart classes.
- **Wiki** (row `f45cf2cb`): 39 pages plus 28 sub-pages, merged `d2d5f03`, `a2ce0a5`, `5464459`, `dee7e11`. The gate passed. 16 of 2609 names have no page.
- **Recall baseline**: 37 of 40 known twins found, 0 of 200 random negatives. The set is in `projects-data/lupin-mobile/reuse-review/negatives-2026.10.20/`. The misses are lupin row `74d0db47`.
- **Reviewer skill** `.claude/skills/reuse-reviewer/SKILL.md`, merged `d925b94`.
- **Queue bug** `45140e2e`: deleting a job now re-fetches the queue, with a test that fails first. Merged `d19bfd8`; APK 2026.10.20 build 1.
- **Handed off**: the librarian tick to Cheech (row `874dff1a`). The cache duplicate `f3d4fc00` is parked until 2026-10-28.
- **Lesson**: check a claimed ruling against the card. Maya's row said P2, but the card said "a finding for later".

## 2026.10.14 | Session `8e50c76c` (Tiffany) — Plan 1 mobile done, then lupin rows from Cheech's list

Crew: Chloé, Pocholo, Tiberius, Rio, John and Extra 1, all Sonnet 5.5, all reaped with mementos. The last two seats went to Mr. Radio, by Rick's ruling.

- **Plan 1 mobile, 100%**: decisions record ruled A, scope class first (`2f422bb`), then the page (`1fd23e8`). María's wrappers merged `90fa022`.
- **Phone fixes**: speech requests carry an utterance id, merged `32f75fd` (row `b6f7f302`). The flaky gate test waits on its condition, merged `9e78016`.
- **Skeleton crew switch** (row `5da989df`): it sits beside the cap dial, and the poke switch is hidden. Merged `40c9d72` and `937d880`; APK 2026.10.14 build 2.
- **Lupin rows from Cheech's list**: Rick split the list among the managers. Landed on the lupin working branch:
  - `4007b4466`: tic rule skips code spans (`07d6d4c7`), dead vote buttons removed (`2650df28`), Retry-now test (`5a8bd0c6`).
  - `ef7256e58`: verifier fixes (`df767922`), real card votes (`ed6db05a`), markdownlint test fix.
- **markdownlint 0.18.1**: installed in lupin's main node_modules (row `47f8c955`). The test container sees it through a bind mount (row `2ac183c2`).
- **Gates**: mobile full gate PASS-WITH-WARNING at `937d880`. Lupin landings ran the unit tier and the bundle test.
- **Not pushed**: every mobile commit since `0ff5b47`.

## 2026.10.13 | Session `5f30c269` (Tiffany) — markdown blocks at commit, wrappers clean, R&D ledger

Crew: Chloé (author), Maya (author) and Tiberius (reviewer), all Sonnet 5.5, all reaped with mementos. Two Claude Code helper jobs ran first; Rick had them stopped and replaced by Lupin workers.

- **Plan 1, mobile steps** (lupin row `ec1854b7`, closed at `8dd037b`). `CLAUDE.md` and `README.md` are at 0 lint findings. An R&D ledger of 115 rows and the R&D read rule, with its test, are in.
- **Markdown gate blocks** (row `696b6744`, open): Rick ruled R1 to R5 on the plan. Each page has a class in `tool/data/markdown_scope.txt`, and the hook and the merge gate refuse by class. Merged `982172b`.
- **Reviews** (rows `ecd452ac`, `9d66ab24`, `105a343f`): Tiberius found nine holes in the gate by running them. All were fixed and re-run before the merge.
- **Command wrappers** (rows `afad632f`, `37fec485`, closed): reinstalled twice from María's cleaned sources, 992 findings to 0, then held at zero. Merged `2f60db8`, `7885efd`, `51333e5`.
- **Open, with Rick**: the decisions record holds 81 findings, and its header forbids editing old lines. Plan section 8 gives the two choices.
- **Plan**: `src/rnd/2026.10.13-plan-1-mobile-markdown-cleanup-and-blocking-plan.md`.
- **Tool tests**: 249 passed at `51333e5`. There is no full merge gate verdict yet; it cannot pass until the decisions record is ruled.
- **Mementos**: Chloé, Maya and Tiberius each left one in `io/mementos/`; the sweep was not run tonight.

## 2026.10.10 | Sessions `de4ce9d3` then `271cba01` (Tiffany 💍) — silent phone found, build line, doc rewrite closed

Crew: Tiberius (author), Chloé (reviewer), Maya (author) and Rio (reviewer), both released in the afternoon. Session `de4ce9d3` died at about 19:20 EDT; `271cba01` picked up from row `79d49618` and Rick's pasted notes. Everything before 19:21 EDT below is from commits, gate logs and `TODO.md`, not from memory.

- **Silent phone** (bug `e0f0faf0`, closed): Master mute was on. The outcome line added in `3bc7670` named it when Rick read the phone at 18:00 EDT; he heard speech at about 18:47 EDT. Also merged: a speech watchdog and four review rounds (`259531c`, `6a9ca61`, `4c26045`), and a banner naming each active silencer with its repaint and rebuild tests (`0dd0655`, `17750b7`, `a672945`, `37a6b20`).
- **Phone socket and logout**: an old listener can no longer tear down the live socket, the session id is taken once the socket is up, logout sends the refresh token and unregisters the push token first. Merged `98a497e`. The late-completion gap is a server change, lupin row `87d19d27`.
- **Build line**: the drawer shows branch, date and a per-day build number (`c07c65d`, `16fc44d`). Latest APK is 2026.10.10 build 8 at `44f723c`, push wake-ups on.
- **Command wrappers** refreshed and backup paths corrected (row `08c4e586`, merge `cbe1854`).
- **Doc-comment rewrite closed** (row `79d49618`): Rick turned all checking off and asked for the job finished. Six commits from Tiberius, each passed by Chloé, merged `d1c1e6e`: six dropped reasons restored, the last 3 public members documented, 92 linter findings in 22 `lib/` files cleared, rule 6 cites a commit (`R-DOC-reason-by-commit`). `lib/` reads 0 linter findings and 0 undocumented public members. The blind taste test before that: new comments preferred 39 to 6.
- **Merge gate runs the doc linter** (row `27548910`, admitted by Rick): no gate step ran it before, which is how the 92 findings went unseen. Merged `45819e4` (`836af40`, `d31726f`).
- **Dropped rows checked** (row `e0d17ef4`, closed): nothing new owed from `a246634e` or `9d7b62e9`; why they were dropped is unverified.
- **Merge gates**: PASS `5663197..44f723c`; PASS-WITH-WARNING `b941543..45819e4` (the range changes the gate's own files; the question whether Chloé's review counts as the human read is with Rick). Earlier in the day: ten PASS and one FAIL (`259531c..6a9ca61`, passed 15 minutes later on a wider range), logs in `io/2026.10.10/tiffany/`.
- **Post-game**: `src/docs/post-games/v0.2.2/2026.10.10-silent-phone-and-doc-closeout-crew-post-game.md`, rulings R19 to R25 (manager, reversible).
- **Held, waiting for Rick**: flaky foreground-gate test (`ff9cc9d3`), R&D ledger for mobile (`e40642c3`).

## 2026.10.09 | Session `de4ce9d3` (Tiffany 💍) — five held rows cleared, two connectivity rulings, blind Dart count

Crew (all Sonnet 5.5): Maya (reviewer), Clayton (author), Pocholo (author, then reviewer), one author seat that got no persona; all released with mementos by 12:05 EDT. Afternoon: Pocholo (tester, released 14:00), Clayton (author, running at this checkpoint). Tip `95c1c02`, not pushed (28 commits ahead of origin). I cleared my own context at 12:31 EDT (session `f6acc646`, same seat).

- **APK scripts build with FCM by default** (row `58ec8260`, closed): `--no-fcm` opts out, `--fcm` still accepted; a stamp test covers both. Merged `60d7be1`, stamp test in `869481b`.
- **Log masking** (bug `8398bfe8`, closed): quoted keys, whole arrays and objects, `secret_key` / `private_key` / `access_key` and plural names, a linear scanner. Maya refused my ruling that any plural name holding a bare number stays readable (`passwords=12345678` printed); only token-count names keep a number now. Merged `869481b`.
- **Analyzer notes** (decision `6f0e209d`, closed; Rick: "Fix both, with tests"): mounted guard in the inbox screen, four `withValues`, notifications and queue on the strict check. Merged `12acb7d`.
- **Connectivity timers never arm while the app is paused** (bug `1b192f22`): three rounds, each from a reviewer finding (pause during start-up, pause before the services start, usage state on a paused start). Merged `f244d73`, `d35feaf`, `4e15c9c`. Rick ruled both open questions at about 14:41 EDT: the phone checks the Lupin server instead of `google.com` and `cloudflare.com`, and `limited` counts as usable in the task list and holding area. Clayton wrote both (12 commits, red test before each fix); Maya reviewed in four rounds (one not yet with three findings, then three passes). Merged `13882d9`; merge gate PASS on `d572558..13882d9` (no new failure, 3 known); APK built, stamp `sha=13882d9 fcm=true dirty=false`. Not checked by anyone: a real phone, the real server, TLS. Both seats released with mementos.
- **Seat-worktree scripts share one library with lupin** (lupin row `c41c090a`, closed): byte-identical copy, the three scripts source it, a usage test that survives the reviewer's mutants. Merged `d5da690`, `95c1c02`. My merge turned lupin's `test_new_worktrees_come_up_tier_capable.py` red because I ran only one of the two lupin files that read mobile's scripts; Chloé's fixture fix landed at lupin `2c24f7fee`, and both files are green from the real checkouts (32 passed, 2 skipped). Closed after a spawn into a new worktree linked Flutter and the Gradle wrapper.
- **Merge gates**: PASS `29a612c..60d7be1`, PASS `60d7be1..f244d73`, PASS-WITH-WARNING `f244d73..d35feaf` (ignores and the exemption list read), PASS `d35feaf..95c1c02`. Suite: no new failure, 3 known. APK built at `95c1c02`, FCM on.
- **Blind Dart symbol count for Cheech** (lupin row `7a963ebf`, Dart leg): 227 of 227 changed files match the index at lupin `ab3fc4557`, 2,577 symbols each side; counter frozen by sha256 before the index ran. The row was missing from my handover; Cheech reminded me.
- **Fresh slice of Dart pairs for Cheech** (row `df97c02b`, closed): from my 819 pairs (45 pilot, 774 sweep), 639 share no symbol with dev 80 or gate 175, and 344 share no file either. Unlabelled, so they test false alarms only. Folder `projects-data/lupin-mobile/dart-fresh-slice-2026.10.09/`.
- **Claim judge** (rows `2847a900`, `9e0dd2dd`): Cheech's extractor revision 2 was not adopted; the gate run is no earlier than 2026-10-10 afternoon.
- **Post-game** for the crew: `src/docs/post-games/v0.2.2/2026.10.09-board-whittling-crew-post-game.md`, rulings R12 to R18 drafted.
- Logs and verdicts under `io/2026.10.09/{tiffany,maya,pocholo}/`.

- **Evening**: Rick's phone check passed all three steps (card, about 18:20 EDT); rows `1b192f22` and `b69dbf0b` closed. He dropped rulings R6 to R11 (row `ea96c8d7` closed) and admitted lupin row `879fe139`.

- **Documentation plan closed (P0 row `b707f92f`)**: both of Cheech's extractor variants failed at 19:02 EDT, so Rick ruled a hand read of a sample in place of the claim judge. Pocholo and Chloé read 242 of 819 pairs (214 kept, 18 moved, 3 to restore, 7 rightly gone; the random 60 found none; a blind cross-check of 25 agreed). A fresh author seat wrote seven comment-only commits, Chloé reviewed (one not yet, then pass), merged `4e317c8`, merge gate PASS. Along the way: mobile comments said the task write doors ignore an undeclared field; the server refuses it with a 422. The full judge run stays owed on held row `79d49618`. Files: `io/2026.10.09/hand-read/`.

- **Transcript console finished overnight (row `768e852f`)**: Rick said the test admin account already exists; María gave the method (`bash -ic`). Tiberius ran the capture and found the only frame with thinking text held live tokens that the capture's check missed; he wrote nothing. Fixes, each reviewed by Chloé (one not yet, then pass): the token check now lives inside `_fixture_lib.write_fixture`; `append_mixed_kinds.json` recaptured (C5.18 green); an empty thinking block shows "Thinking (not recorded)"; `append_thinking.json` captured; the `pending-capture` tag retired; the gate's known-failure list rebuilt to zero. Merges `efd683e`, `8e7132e`, `bade1da`, each merge gate passed; suite 2915 passed, 0 failed; APK built at `8e7132e`. Stop poke steps for Rick: `src/docs/phone-checks/2026.10.09-stop-poke-switch-phone-check.md`. Receipts: `io/2026.10.09/{chloe,tiberius,tiffany}/`.

- **2026-10-10 midday**: Rick ran the Stop poke phone check (off 11:45, on 11:46 EDT, both confirmed at my seat) and un-parked rows `ee68d5e7` and `768e852f`; both closed. He then reported no speech on the phone and asked for a build line in the main menu.
  - **Build line** (Maya, `84ba4b0`, Chloé PASS, merge `c07c65d`): `lib/core/build_info.dart`, a pinned drawer footer, stamped by `src/scripts/build-apk-on-server.sh`.
  - **Speech** (Tiberius; Chloé reviewed five hand-overs, two NOT YET): watchdog and bounded on-device speaks, an outcome line in the Speech queue sheet, serialized on-device speech, her 13 driven scenarios kept as `test/unit/services/tts/on_device_speech_serialization_test.dart`. Merges `259531c`, `6a9ca61`, `4c26045`. The gate failed once on `6a9ca61` (a renamed test id, AC-G2) and passed on `4c26045`; suite 2959 passed, 0 failed. Cause on Rick's phone still unproven.
  - APK built at `4c26045`, 13:12 EDT. Receipts: `io/2026.10.10/{tiffany,chloe,tiberius}/`.

  - **Version line** (afternoon; Maya `d689996`, `96fd562`; Rio NOT YET then PASS; merge `16fc44d`, gate PASS): the drawer shows the branch over `yyyy.mm.dd build N`, counter in `io/build-counter`. APK build 4 at `16fc44d`, 15:39 EDT. Receipts: `io/2026.10.10/rio/`.

  - **Evening**: phone socket and logout fixes (Tiberius `0d6f56b`, Chloé PASS, merge `98a497e`, gate PASS over `5eaaa2a..98a497e`): listeners bound to their own channel, the previous channel closed, one failure one reconnect, logout sends the refresh token and unregisters push first. Rick installed build 4 and at 18:00 EDT read the cause off the Speech queue sheet: Master mute was on. A census of every control that silences speech: `io/2026.10.10/tiberius/census-speech-silencing-controls.md`. Extractor A2 failed the Dart dev 80 check, so the judge run (row `79d49618`) stays held. I cleared my own context at 18:13 EDT (session `068dfb3b`, same seat).

  - **Late evening** (all Tiberius or Maya, each reviewed by Chloé, each merge gated, suite 0 failing):
    - Speech-silenced banner and logout keystore read guard, merge `0dd0655`; logout delete guard and quiet-hours wording, `17750b7`; banner repaints on a bypass toggle, `a672945` (APK build 7, 18:39 EDT); tests pinning banner rebuilds, `37a6b20`.
    - Command wrappers refreshed to planning-is-prompting `05ec88d` and backup paths corrected in the wrappers and `CLAUDE.md`, merge `cbe1854` (Maya; row `08c4e586` closed; sha sent to María).
    - Rick heard the phone speak after turning Master mute off; speech bug `e0f0faf0` closed.
    - Rick rejected the claim-judge premise and chose an automated blind taste test; brief `io/2026.10.10/tiffany/brief-blind-taste-test.md`, pilot running at this checkpoint (row `79d49618`).
    - Flaky test found and reproduced under load (held row `ff9cc9d3`).

**RESUME HERE (checkpoint, 2026-10-10 19:00 EDT; replaces the lines below):** (1) Tiberius's taste test pilot report in `io/2026.10.10/taste-test/`, Chloé's check, then the numbers and the code-check plan to Rick. (2) Flaky test row `ff9cc9d3` waits on Rick's admission. (3) Post-game for today's crew at session end. Seats up: Tiberius, Chloé; nothing pushed; APK build 7 ready.

**RESUME HERE (superseded, 2026-10-10 18:17 EDT):** (1) Chloé's verdict on the mute banner `0d6f56b..d5ccb9a` (Tiberius), then merge, gate, build 5. (2) Chloé's verdict on the wrappers `5eaaa2a..4db931e` (Maya), then merge, gate, the sha to María (row `08c4e586`, held). (3) Rick says Master mute is off; send a test; close `e0f0faf0` only when he says he heard speech. (4) Judge run: Rick's hold, run or drop. (5) Post-game for today's crew at session end. Seats up: Tiberius, Maya, Chloé; nothing pushed.

**RESUME HERE (superseded, 2026-10-10 16:02 EDT):** (1) Rick installs build 4 and says "installed"; respawn Tiberius from `io/mementos/tiberius.md`, send a test; if silent, Rick reads the top line of the Speech queue sheet (row `e0f0faf0`). (2) When Rick approves the admit request on `79d49618`, staff the judge run. (3) Phone socket defects are owed on `e0f0faf0`, not started. (4) Rick: rulings R12 to R18. No seats running; nothing pushed.

**RESUME HERE (superseded, 2026-10-10 13:14 EDT):** (1) Rick installs the 13:12 build and says "installed"; send a test; if silent, he reads the top line of the Speech queue sheet and that goes to Tiberius (seat `cc-author-tiffany-1`, up). (2) When the ticket gate opens, file rows for the speech bug, the build line and the socket teardown loop; they are recorded on row `79d49618` meanwhile. (3) Rick: admit `79d49618` (judge run ready), rulings R12 to R18, the `pubspec.yaml` version. Nothing pushed.

**RESUME HERE (superseded, 2026-10-10 00:26 EDT):** (1) Rick: approver sign-in to move `768e852f` and `ee68d5e7` out of parked; the Stop poke phone check; admit `79d49618`; rulings R12 to R18; deploy the APK. (2) When Cheech says the `final_absent` change landed, staff the judge run over all 819 pairs. (3) No seats running; seeds are `io/mementos/tiberius.md` and `io/mementos/chloe.md`; nothing pushed.

**RESUME HERE (superseded, 19:51 EDT):** (1) Rick: rulings R12 to R18 (link sent); admit row `79d49618`; the Stop poke flip (`ee68d5e7`: phone, Settings, Notifications, switch "Stop poke", admin sign-in) and transcript capture (`768e852f`). (2) When Cheech reports a passing Dart extractor, run the judge over all 819 pairs (row `79d49618`). (3) No seats running; nothing pushed. Earlier line: (2) Rick: rulings R6 to R11 (`ea96c8d7`) and R12 to R18; push. (3) Cheech's gate run, chase 2026-10-10 14:00 EDT, then the judge over the pilot and the sweep.
