---
capability: background-jobs-format
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.background_jobs.domain.job_format.stateLabel@10d0fc39d6
  - lupin-mobile:lib.features.background_jobs.domain.job_format.formatWhen@75aeacbc0f
  - lupin-mobile:lib.features.background_jobs.domain.job_format.formatCount@514480dfd7
  - lupin-mobile:lib.features.background_jobs.domain.job_format.trendArrow@9a2c530713
  - lupin-mobile:lib.features.background_jobs.domain.job_format.headerLine@1df51cb7b4
  - lupin-mobile:lib.features.background_jobs.domain.job_format.badgeText@fddd52d41a
  - lupin-mobile:lib.features.background_jobs.domain.job_format.lastRunText@adc992085a
  - lupin-mobile:lib.features.background_jobs.domain.job_format.lastFinishedText@0d13c846a8
  - lupin-mobile:lib.features.background_jobs.domain.job_format.secondLine@dc9bc97b7f
  - lupin-mobile:lib.features.background_jobs.domain.job_format.scanText@4bce0d7a53
  - lupin-mobile:lib.features.background_jobs.domain.job_format.freshnessText@cf9adfc495
  - lupin-mobile:lib.features.background_jobs.domain.job_format.fixText@b02cae7b8c
  - lupin-mobile:lib.features.background_jobs.domain.job_format.clearsText@2d6d57e85e
  - lupin-mobile:lib.features.background_jobs.domain.job_format.figuresLine@ac9725d4f4
  - lupin-mobile:lib.features.background_jobs.domain.job_format.notReportedNames@3d63f4cb69
  - lupin-mobile:lib.features.background_jobs.domain.job_format.graceText@a189ffa0b4
  - lupin-mobile:lib.features.background_jobs.domain.job_format.notifyIntervalText@2a001b81ad
  - lupin-mobile:lib.features.background_jobs.domain.job_format.switchStateText@3378d05c09
  - lupin-mobile:lib.features.background_jobs.domain.job_format.switchReadsText@dc0ca68f5e
  - lupin-mobile:lib.features.background_jobs.domain.job_format.switchChangedText@031ec3b6b9
  - lupin-mobile:lib.features.background_jobs.domain.job_format.switchInsideText@30b45142e1
---
# Background jobs format

The text rules behind each [[background-jobs]] line, copied word for word from the desktop pane so both clients agree.

## What it does
- `formatWhen` prints a wall time from the ISO text, with the server's `generatedAt` as today. The phone's clock plays no part.
- `headerLine` counts states in a fixed order and leaves out cron-only rows. `secondLine` is the last run and when it finished, or a cron-only row's schedule.
- `switchInsideText` says "off while <host> is off" for a job that runs inside a switched-off host's tick, else null. It asks `CronJobList.isOffWithHost` and holds no rule of its own.
- `figuresLine` joins scan, fix and clears; a missing figure prints as not reported. Whole days print without a decimal point.

## Don't
- Don't reword a rule here alone. Change the desktop's rule with it, or the two clients disagree.
