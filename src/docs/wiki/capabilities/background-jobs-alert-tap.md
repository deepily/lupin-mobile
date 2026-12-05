---
capability: background-jobs-alert-tap
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.background_jobs.domain.job_alert.JobAlert@f037c4ecb5
  - lupin-mobile:lib.features.background_jobs.presentation.background_jobs_route.backgroundJobsScreen@b1226d2eb7
  - lupin-mobile:lib.features.background_jobs.presentation.background_jobs_route.openJobAlert@69295bac0b
  - lupin-mobile:lib.features.background_jobs.presentation.background_jobs_route.JobAlertTap@2aac8ff4f9
---
# Background jobs alert tap

A tap on a server job alert opens the [[background-jobs]] pane scrolled to that job and expanded. The pane is opened through one route builder from Home, the Focus drawer and an alert.

## What it does
- `JobAlert.parse` reads an `alert` whose text is `Background job <name> is <STATE>: <reason>`, as the arbiter's job alert watcher writes it. The name runs to the last ` is <STATE>:`.
- `JobAlert.matches` takes a job row by its title, and a target row by `<title> (<target>)`.
- `backgroundJobsScreen` builds the pane host with a fresh bloc. `openJobAlert` pushes it with the alert as its focus.
- `JobAlertTap` wraps a conversation card and makes it open the alert's job; any other notification is returned unchanged. The Focus chat bubble does the same through its own tap.
- The pane applies the focus once, on the first read with rows: it opens the tile and scrolls it into view. A name with no matching job opens the pane at the top.

## Don't
- Don't match on the job id. The alert carries the title, which is what the watcher writes.

## Invariants
- A message cut short before its state is not a job alert.
