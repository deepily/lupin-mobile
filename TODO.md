# TODO

## Resume here: 2026-12-31 (Clayton)

The working branch is `wip-v0.2.8-2026.12.31-tracking-lupin`, at merged main plus this tracking commit. v0.2.6 is merged (pull request 6, `896ee94`) and released.

### Decisions Log — 2026-12-31 (session `85f2cfe1`, Clayton)

- Rick: open the mobile pull request once Lupin v0.2.6 merges, then track v0.2.8; the skipped number is deliberate (voice).
- Rick: the session may merge the mobile pull request itself (voice), and tag and release v0.2.6 (card).

## Earlier: 2026-12-09 close (Tiffany)

The working branch is `wip-v0.2.6-2026.12.08-tracking-lupin`, at main plus this tracking commit. My board is empty: no open, queued or held rows.

- [x] P0 `e1778814` (mobile on the full code-health stack) closed 9 Dec, with 9, 8 and 8 green days (count in row `c98d6e82`).
- [ ] The code-health jobs keep running on their own; if one goes red, it reports through Cheech's code-health surfaces.

### Decisions Log — 2026-12-09 (session `8c2e0435`, Tiffany)

- Rick: start counting the seven green days (voice). The measured count showed the 4 Dec gate was already met, with 9, 8 and 8 green days.
- Rick: the mobile code-health mission is Tiffany's, so Cheech reaped Rachel's seat and handed the rows back.
- Rick: close the P0 now, then end the session with a push and a backup (voice).

## Earlier: 2026-12-05 close (Tiffany)

The working branch was `wip-v0.2.3-2026.11.04-tracking-lupin` at `755ad23` plus the close's tracking commit.

- [x] P0 `e1778814`: closed 2026-12-09.
- [ ] Rick has APK build 3 at `755ad23` ready to deploy.
- [ ] Emulator tests: add a test whenever a pane change needs an on-screen check; `src/scripts/run-emulator-tests.sh` in the main checkout, then rebuild the phone APK.
- [ ] Optional tidy-up from Rachel: `job_tile.dart` `_link` could use `kind.isTappable`.

### Decisions Log — 2026-12-05 (session `37b0ca27`, Tiffany)

- Rick: start the P1 (Background Jobs pane) and the rest of the board (voice).
- Rick: install an emulator only if it can drive real end-to-end tests, not just screenshots. Then: "Yes, set it up"; added to the kvm group; fleet cap raised by one.
- Tiffany: the phone keeps getting debug builds, so the debug banner in María's screenshot is expected.
- Tiffany: the Background Jobs header follows the desktop formula (listed jobs, schedules off). Reporting-off moved to a closing line.
- Cheech: Clayton's pinned snapshot was kept as evidence until his stack landed (`fd22ab701`), then released.
- Rick: ask to unpark with an approve link, because the unpark cards were lost (Lupin bug `cfb44e86`).
- Rick: end of session with a push and a backup (voice).

## Earlier: 2026-12-04 close (Tiffany)

The working branch is `wip-v0.2.3-2026.11.04-tracking-lupin` at `464287f` plus the close's tracking commit. Owed work is in the store.

- [ ] First job: staff María's Background Jobs pane (row `32783f63`, P0, María accountable). The plan is in planning-is-prompting `src/rnd/2026.12.04-mobile-background-jobs-view-plan.md`. DM María the merge sha and an emulator screenshot per step.
- [ ] Held row `5809bcdd` (P5): podcast, presentation and research-to-podcast requests still carry an unused `toJson`. Staff on Rick's approval.
- [ ] Parked row `323a8d3e`: the duplicate-check cap reset needs Rick to unpark it. The daily cap was spent again on 4 Dec (982 of 800).
- [ ] 8 wiki rollups wait on Lupin row `3fc1300d` (Cheech); `e1778814` chases 8 Dec.
- [ ] Hooks: a fresh clone needs `LUPIN_ROOT=... tool/install-git-hooks.sh`; Lupin bug `a5d550c2` (scope lookup by folder name) is held for Rick.

### Decisions Log — 2026-12-04 (session `ab0ce2ad`, Tiffany)

- Rick: spin up workers to dispatch the board (voice); later approved Rio's four held rows.
- Tiffany: held the hooks switch until Lupin's gate honoured the scope file, because switching earlier would have refused every dated history and TODO commit.
- Cheech: the pre-commit chain has no reuse step, because reuse needs the call log; the :8000 job carries the reuse check.
- Tiffany: reuse start key for lupin-mobile set at `464287f` (Cheech landed it), so only new code owes reuse outcome lines.
- Rick: Background Jobs pane starts next session, not during last call (card, 22:35).
- Rick: Last Call 22:30, close 22:40 with a push and a backup (broadcast `78abed3c`).

## Earlier: 2026-12-02 close (Tiffany)

The working branch is `wip-v0.2.3-2026.11.04-tracking-lupin` at `860de53` plus the close's tracking commit. Owed work is in the store; my board is clear.

- [ ] Held Lupin row `3fc1300d` (P5): the indexer should skip `tool/test_*.py` for lupin-mobile. Once Rick approves, staff it; it clears the last 8 wiki lint findings.
- [ ] 4 Dec at 09:00 Eastern: when the duplicate-check pass has cleared, set the mobile cap back to 800 (parked row `323a8d3e`). 57 definitions were left on 2 Dec.
- [ ] The main conversation screen shows no answer forecast, because its wire model has no `prediction_hint`. Revisit only if the server starts sending it there.
- [ ] Next time this seat needs the reuse tools, ask Rick to reconnect cosa-voice with `/mcp` (Cheech's 18:01 extractor change).
- [ ] Housekeeping: seat tree `.claude/worktrees/seat-cc-author-tiffany-3` is kept for the janitor.

### Decisions Log — 2026-12-02 (session `40079b3b`, Tiffany)

- Rick: look into the failed reuse sweep and file a ticket for a fallback strategy (voice). It was a false alarm (server down until 10:16, then the lock); the fix is Lupin row `014b5287`.
- Rick: released the cron install and the 15 fold rows, then the three follow-ups (holding area).
- Tiffany: a measured bug is fixed without Rick's sign-off (the 30 s retry timeout, row `5f5339e6`).
- Tiffany: the vendored doc-lint `_blank` duplicate stays, because those files must stay byte-identical to Lupin.
- Tiffany: three request models keep their own toJson, because their endpoints rename keys.
- Tiffany: the forecast ticket `cd94755a` was taken on Rick's 24 Nov ruling ("File it as a ticket for Tiffany"), which overrides the earlier park.
- Tiffany: the last 8 wiki lint findings share one cause, so one Lupin row covers them.
- Rick: archive the older TODO closes; end of session with a push and a backup (voice).

## Earlier: 2026-12-01 close (Tiffany)

The working branch is `wip-v0.2.3-2026.11.04-tracking-lupin` at `fed06ee` plus the evening close's tracking commit. Owed work is in the store.

- [ ] 2 Dec at 09:00 Eastern: recheck the mobile vector refresh (row `43d7d6e8`); when a fresh set lands, close `82abdf75` too.
- [x] Staffed and merged both fold rows on 1 Dec evening: `d7ca5ae1` at `72bc445`, `7f1a3a89` at `fed06ee`; APK build 6.
- [ ] Staff held rows `34c3ad51` (late final bloc in the pane-visibility mixin) and `78337b33` (filer header confirm sheet) once Rick approves.
- [ ] Triage each day's new duplicate-check rows while the initial full pass runs.
- [ ] 4 Dec at 09:00 Eastern: when the pass has cleared, set the mobile duplicate-check cap back to 800 (parked row `323a8d3e`).
- [ ] Housekeeping: delete the abandoned branch `author/clayton-dupfold-2026.11.30`; also the older merged worktrees and `718a205`.

### Decisions Log — 2026-12-01 (session `f460ed5b`, Tiffany)

- Rick: P0 and P1 first under skeleton crew; skeleton crew turned off mid-morning (broadcasts).
- Rick: "Don't bury the lead"; questions to him go through action-required asks (voice).
- Rick: promoted 13 P5 rows, then end of session with a push and a backup (voice).
- Tiffany: the duplicate-check seats rule only and change no code; folds go to follow-up rows held for Rick.
- Tiffany: the stale vector set is not force-rebuilt, because that would race the running cron refresh for the same hourly cap.
- Rick: approved both fold rows in the evening, then a second close with a push and a backup once the workers finish (voice).
- Tiffany: the two fold rows overlapped on two items, so each went to one row only; the large diff got an independent review before merge.
- Rick: double the mobile duplicate-check daily cap to 1600 until the backlog clears, then back to 800 (voice).
- Tiffany: the lupin branch is left unpushed, because its 34 unpushed commits belong to other sessions.

## Earlier: 2026-11-30 close (Tiffany)

The working branch was at the 30 Nov merges (`6b310d7`, `dfcaab1`, `8a88bd7`).

### Decisions Log — 2026-11-30 (session `1b490ab0`, Tiffany)

- Rick: start the code-reuse work with the mobile app as the trial repo (voice).
- Rick: tonight, "Both, with a helper": duplicate triage plus the scheduled-jobs section (card answer). This replaces his "later in the week".
- Tiffany: the scheduled-jobs feature is a screen, not an accordion, because the row says to model it on fleet_status.
- Tiffany: the live admin flip is Rick's first phone check; Mr. Radio agreed.
- Rick: no PR and no merge to main tonight; no freeze (relayed by Mr. Radio).

## Earlier: 2026-11-16 close (Tiffany)

The working branch is `wip-v0.2.3-2026.11.04-tracking-lupin`, which is ready for the PR to main tomorrow morning. Owed work is in the store.

- [ ] Morning: run the full `python3 tool/merge_gate.py --base main` (it includes the suite and AC-G2) in the main checkout, then open the PR.
- [ ] After the PR merges: re-ask Rick about the mobile scheduled-jobs accordion (row `e8e21514`, chase 18 Nov).
- [ ] Housekeeping: remove the three merged worktrees, and decide on branch `wip-repin-notification-bloc-2026.11.09` (`718a205`).

### Decisions Log — 2026-11-16 (session `34977a92`, Tiffany)

- Rick: build the mobile scheduled-jobs accordion "After the PR" (card answer).
- Tiffany: allowed the analyzer ignore in `ask_spoken_stream_test.dart`. It is an unchanged `avoid_print` on a diagnostic line.

## Earlier: 2026-11-14 close (Tiffany)

The working branch is `wip-v0.2.3-2026.11.04-tracking-lupin`, pushed at this session end. The APK is "2026.11.14 build 3" (`7f05939`, FCM). Owed work is in the store.

- [ ] Code-health Phase 2 (rows `adc98845`, `4adc2850`, `032ee125`, `4ebc3c6e`; chase 16 Nov) starts when Cheech's Phase 1 (`dbbe93a0`, last step `d2a18b64`) is done. The umbrella row `e1778814` is still held for Rick.
- [x] Earbud taps on the Pixel (rows `c643b1b0` and `bcc9cba3`, merge `7f05939`); pocket mode `3a8005c1` dropped. Session `925e1e93`

### Decisions Log — 2026-11-14 (session `925e1e93`, Tiffany)

- Rick: real beeps over a silent stream for winning the earbud taps (card). Of the silent stream he said: "sounds a lot like a kludgey ugly workaround".
- Rick: "I don't want to be the tester". He took the problem statement to an outside expert, then chose "Ship it, I verify". When the server adb setup was refused, he chose a one-tap check.
- Rick: 2 of 3 is a pass; "mark it as finished for the moment". Pocket mode `3a8005c1` dropped (card yes).
- Tiffany: the earbud dump script stays in `src/scripts/`, for the next routing question.

## 📦 Archived TODO content
- **[2026-10-31-to-11-11-todo.md](todo-archive/2026-10-31-to-11-11-todo.md)**: the dated close blocks from 11-11 back to 10-31. Archived 2026-12-02.
- **[2026-09-23-to-10-20-todo.md](todo-archive/2026-09-23-to-10-20-todo.md)**: dated blocks from the 10-20 close back to 09-23, including the v0.2.2 branch handoff of 09-30. Archived 2026-11-04.
- **[2026-08-21-to-09-22-todo.md](todo-archive/2026-08-21-to-09-22-todo.md)**: the dated sections 09-22 back to 08-21, plus the May and June "START HERE" blocks. Archived 2026-09-26.
- **[2026-04-15-to-06-12-todo.md](todo-archive/2026-04-15-to-06-12-todo.md)** — postgame decisions (2026-06-12), ✅ COMPLETED blocks (05-23, 06-12), 2026-05-07 breadcrumb, superseded voice-persona HUMAN-gate runbook, 2026-05-21 parked conditionals, all completed `[x]` items through 2026-08-21. Archived 2026-08-21.

---

## Pending

### ⚡ First thing next session — hygiene-commit follow-ups (from 2026-04-23 gitignore cleanup, commit `edaec79`)
- [ ] [LUPIN-MOBILE] Decide whether to add a `history.md` one-liner for commit `edaec79` — the chore is fully documented in the commit message itself; decision is: keep history.md for feature/bug work only, or backfill a one-liner for this cleanup.
- [ ] [LUPIN-MOBILE] Decide whether to purge `build_runner.dart-3.8.0.snapshot` (~26MB binary) from git history — requires `git filter-repo` + force-push; permanently reduces clone size but rewrites history. Only worth it if the repo is mirrored/cloned frequently.
- [ ] [LUPIN-MOBILE] Audit parent Lupin + other sub-repos (cosa, lupin-plugin-firefox) for the same gitignore gaps — consistency pass; may not apply since those aren't Flutter projects, but .claude-session.md / __pycache__ gaps might recur elsewhere. (Out of scope for lupin-mobile repo; would need to be done in each repo's own context.)

### On-Device Sanity Pass (login confirmed on device 2026-04-17; remaining sanity checks still open)
- [ ] [LUPIN-MOBILE] Device sanity: open Inbox (widget-level covered by `inbox_screen_test.dart` × 4 cases)
- [ ] [LUPIN-MOBILE] Device sanity: respond to an ask_yes_no from Inbox (widget-level covered by `conversation_screen_test.dart` × 3 cases)
- [ ] [LUPIN-MOBILE] Device sanity: Trust Dashboard renders (widget-level covered by `trust_dashboard_screen_test.dart` × 3 cases)
- [ ] [LUPIN-MOBILE] Device sanity: DeepResearch dry-run submits (widget-level covered by `deep_research_form_test.dart` × 3 cases)
- [ ] [LUPIN-MOBILE] Device sanity: run `integration_test/smoke_hello_test.dart` via `flutter test integration_test/` on emulator (proves scaffolding)

### Tier 2 — Notifications + Decision Proxy (polish remaining)
- [x] [LUPIN-MOBILE] The shared `lib/shared/models/notification_item.dart` is now an unused twin. The cache layer that imported it is gone (`1977bc7`, `acea076`), and only `test/unit/models_test.dart` imports the `models.dart` barrel. Its removal is in fold row `d7ca5ae1` (1 Dec).

### Agent-narration TTS (new 2026-04-21)
- [ ] [LUPIN-MOBILE] On-device verify TTS: live ElevenLabs audio plays in the emulator (user's laptop); injected `quota_exceeded` falls back to `flutter_tts` cleanly. **Scenario #7 is the regression test for the 2026-04-24 overlap fix.**
- [ ] [LUPIN-MOBILE] Future: ElevenLabs voice/config customization per agent/context (currently uses backend defaults only)

### Notification audio-on-receipt (new 2026-04-21)
- [ ] [LUPIN-MOBILE] ~~Phase 5 — Background FCM handler~~ — **DEFERRED INDEFINITELY** per 2026-04-21 decision. Conditions for revisiting documented in R&D doc section 7. Mobile implementation notes remain in `2026.04.21-notification-audio-on-receipt-plan.md` Phase 5 (still accurate when triggered — switch to silent-relay variant per R&D recommendation).
- [ ] [LUPIN-MOBILE] On-device verify: urgent notification plays correct MP3 + speaks message (laptop + emulator; user to run)

### Tier 4 — Agentic (polish + deferred)
- [scope decision 2026-04-22] **TimeSavedDashboard + StatsRepository + StatsBloc + `fl_chart`** — deferred indefinitely per user; not in any current slate. Re-add only on explicit request.
- [ ] [LUPIN-MOBILE] On-device verify Phase 4a — load a podcast/research-podcast artifact (or any MP3 path until Phase 4b backend fix lands), test play/pause/stop/share + audio-focus interaction with TTS narration. Bucket with the existing TTS on-device verification.
- [ ] [LUPIN-MOBILE] **Phase 4b (deferred, blocked on cross-repo)**: switch `JobDetailScreen` for `pg-*`/`rp-*` jobs to use real `audioPath` field — blocked on parent Lupin exposing `artifacts['audio_path']` in queue metadata. See `bug-fix-queue.md` Cross-Repo entry.

### Testing Playbook — Stage 4+ (deferred with revisit triggers)
- [x] [LUPIN-MOBILE] **Legacy quarantine triage pass**: resolved 2026-09-16 by deletion (Rick's ruling, row `5ac999f5`). Files remain in git history before that commit.
- [ ] [LUPIN-MOBILE] Alchemist visual-regression goldens — revisit when inbox tile / DR form / trust chip sees ≥2 regressions in a month
- [ ] [LUPIN-MOBILE] Patrol 4.x native-dialog support — revisit when app requests runtime permissions (mic, notifications) and smokes can't pass them via taps
- [ ] [LUPIN-MOBILE] Maestro MCP flows — revisit after `integration_test/` has ≥5 flows and CI parallelization matters
- [ ] [LUPIN-MOBILE] Fixture coverage for agentic endpoints (DR submit, podcast, etc.) — Stages 2/3 covered auth/notifications/decision-proxy; agentic is the remaining domain
- [ ] [LUPIN-MOBILE] CI job that runs `capture-*-fixtures.py` on a schedule + opens a PR when fixtures diff — catches silent backend drift

### Cross-cutting

### Decisions pending — Rick (2026-09-17)
- [x] [LUPIN-MOBILE] **Focus rail's opening lens — RULED 2026-09-18: keep Live.** keep Live (activity within 1 hour, sent or received since `6dba6fc`) or default to 24h on the phone? One-line change plus tests, own commit. Asked 2026-09-17, unanswered.
- [x] [LUPIN-MOBILE] **Open Fold: documents beside or below? — RULED 2026-09-18: a toggle in the viewer, remembered.** Rick's idea (2026-09-18): open docs and abstracts in the bottom half so tables use the full ~840 dp instead of being crushed at ~420. Options put to him: (a) a beside/below toggle in the viewer's title bar, remembered — **recommended**, since tables want below and prose reads fine beside; (b) a Settings switch; (c) always below, at the cost of the conversation shrinking to about three bubbles; (d) not now. Asked 2026-09-18 three times: Rick says he answered the first two, but both came back to me as timeouts, so his answers never arrived. The ticket gate refused a store row, so it's tracked here.
- [x] [LUPIN-MOBILE] **Branch `tiffany/release-picker-2` — RULED 2026-09-18: deleted (was `8314a06`).** It has 2 commits from 09-15 (`7fd0e8c`, `8314a06`) that were never merged. The release-picker fix already shipped from `tiffany/release-picker` (`a012748`) and row `2070a906` is dropped. Recommended: **delete**. Alternative: diff its visibility tests against what shipped and merge anything stronger. Asked 2026-09-18, timed out.
- [x] [LUPIN-MOBILE] **`.heartbeat-hold-71d94067-…json` — RULED 2026-09-18: deleted.** It's my expired, untracked hold file from 09-15. The auto-mode check blocked `rm`, so it needs Rick's word (or María's cleanup script). Asked 2026-09-18, timed out.
- [ ] [LUPIN-MOBILE] **Device confirmation owed for seven local commits** (`bc98024` `cfb8285` `6dba6fc` `cf5280a` `91b2139` `d7aaacd` `fc8d9dc`) plus `a2f1d75` (v2 transcribe, row `c3fc62bf`). One rebuild covers all of them.
