---
capability: background-jobs
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.background_jobs.data.background_jobs_repository.BackgroundJobsRepository@ae94d4094a
  - lupin-mobile:lib.features.background_jobs.data.cron_job_models.CronJob@97a66ecdd3
  - lupin-mobile:lib.features.background_jobs.data.cron_job_models.CronJobList@734e302c9f
  - lupin-mobile:lib.features.background_jobs.data.job_models.BackgroundJobsSnapshot@0ec1714981
  - lupin-mobile:lib.features.background_jobs.data.job_models.mergeJobs@47978b843d
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobRunResult@8ef5fa2741
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsEvent@f139f0070e
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsLoaded@6e4c0bd3c2
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobSwitchChanged@99d0a8dfff
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsFailed@7fc2e2a868
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsRefreshRequested@cade076d27
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsState@fcbdf0fefc
  - lupin-mobile:lib.features.background_jobs.domain.background_jobs_bloc.BackgroundJobsBloc@ec47c1da92
  - lupin-mobile:lib.features.background_jobs.presentation.background_jobs_pane.BackgroundJobsPane@f8da90ff97
  - lupin-mobile:lib.features.background_jobs.presentation.job_tile.JobTile@15743bba38
  - lupin-mobile:lib.features.background_jobs.presentation.job_tile.stripColor@ed95a6f06a
---
# Background jobs

The Background Jobs pane shows every job the server knows: its health, its on/off switch and Run now. It replaced the Scheduled Jobs pane. It polls like the other panes, see [[pane-polling-and-visibility]]. The fields are on [[background-jobs-models]] and the text rules on [[background-jobs-format]].

## What it does
- `BackgroundJobsRepository.fetch` reads `GET /api/jobs/summary` and `GET /api/cron-jobs` in parallel. `mergeJobs` joins them by job id, summary order first, then switches with no summary entry as cron-only rows.
- When one endpoint fails, `fetch` returns the other plus a problem sentence. It raises `FleetApiException` (see [[fleet-status-models-and-bloc]]) only when both fail.
- `runNow` posts `/api/jobs/<job>/run`. Each refusal is a `JobRunResult` sentence, the server's detail when it sends one. `setEnabled` puts `{"on": ...}` and returns the row read back, or null.
- `BackgroundJobsBloc` applies `cron_job_switch_changed` frames through `BackgroundJobsSnapshot.withCronRows`, which swaps the rows into the switch list with `CronJobList.withRows`. A switch change during a read beats the read's copy, and a read that lands after a newer one is dropped.
- `BackgroundJobsPane` has a count line, the state summary and a sort menu in its header, because the host screen has no app-bar actions. The count is every listed row, with the number of switches that are off in parentheses. The list ends with a line saying how many jobs have reporting switched off, shown only when the server's count is above zero. Each `JobTile` is two lines and expands to the figures, switch, Run now and links.
- Turning off an alarm job asks first, because its being off silences what would report it.

## Don't
- Don't show Run now to anyone but the operator, or enable the switch for a non-administrator. The server sets both flags.
- Don't register the bloc at the app root. It is route-scoped and closes its frame subscription with the route.

## Invariants
- A failed read never clears the rows already shown.
