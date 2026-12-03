---
capability: scheduled-jobs
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.scheduled_jobs.data.cron_job_models.CronJob@97a66ecdd3
  - lupin-mobile:lib.features.scheduled_jobs.data.cron_job_models.CronJobList@734e302c9f
  - lupin-mobile:lib.features.scheduled_jobs.data.cron_job_repository.CronJobRepository@e758cca896
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsEvent@f20f0fc5dd
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsLoaded@5349d7aa4e
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobChanged@91e66b9e52
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsFailed@49a83034b9
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsRefreshRequested@422d9bb7ab
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsState@aaf9d4f364
  - lupin-mobile:lib.features.scheduled_jobs.domain.scheduled_jobs_bloc.ScheduledJobsBloc@ca76810576
  - lupin-mobile:lib.features.scheduled_jobs.presentation.scheduled_jobs_pane.ScheduledJobsPane@a3e4bd533b
---
# Scheduled jobs

The Scheduled Jobs pane lists the server's cron jobs, each with an on/off switch. Only an administrator login can flip a switch. It polls like the other panes, see [[pane-polling-and-visibility]].

## What it does
- `CronJobRepository` makes two calls: `GET /api/cron-jobs` for the list and `PUT /api/cron-jobs/<job>/enabled` with `{"on": ...}` for a flip.
- Refusals become `FleetApiException`, the type [[fleet-status-models-and-bloc]] uses. A cancelled read is rethrown as it is.
- `setEnabled` returns the row the server read back, or null when a 2xx body holds no usable row.
- `CronJob.fromJson` returns null for a body with no `job` id. `enabled` is null unless the server sent a JSON boolean. `honoured`, `drift` and `alarm` are true only for a JSON `true`.
- `CronJobList` keeps the rows in registry order and `callerIsAdmin`, which the server decides. `withRows` swaps in rows by job id. `isOffWithHost` is true for a job inside another job's tick when that job is off.
- `ScheduledJobsBloc` uses both pane mixins and applies `cron_job_switch_changed` socket frames as `ScheduledJobChanged`.
- A change that lands during a read wins over that read's copy of the row. The bloc numbers each change to tell which are newer.
- A failed read keeps the rows on screen and sets `error`. A cancelled read adds nothing.
- `setEnabled` never stores the requested value. On a refusal it re-reads the list and rethrows, so the row shows the server's sentence.
- `ScheduledJobsPane` shows each job as on, off or unknown, with its schedule, who changed it and when, and a note for each oddity.
- Turning off an alarm job asks first, because its being off silences what would report it.

## Don't
- Don't enable the switch for a non-administrator. The pane disables it and shows a read-only line, and the server answers 403.
- Don't register the bloc at the app root. It is route-scoped and closes its frame subscription with the route.

## Invariants
- The switch is enabled only for an administrator, a job that honours its switch, a known state and no write in flight.
- A failed read never clears the rows already shown.
