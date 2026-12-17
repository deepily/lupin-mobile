---
capability: background-jobs-models
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobState@c9d0941cf4
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobReason@92e8d43fe7
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobAttempt@927a189bd5
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobStripEntry@cc4abe4b66
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobPoint@76a90b0d0c
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobFreshness@8642fceb5e
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobScanDebt@b76bad17b1
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobFixDebt@7991ce3413
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobSchedule@1a97a3ad67
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobLiveness@2c87694f8d
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobLink@1a1b26d5ac
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobEntry@7eb02960a7
  - lupin-mobile:lib.features.background_jobs.data.job_models.JobsSummary@e22396845d
  - lupin-mobile:lib.features.background_jobs.domain.job_format.JobSortKey@4f054de91e
  - lupin-mobile:lib.features.background_jobs.domain.job_format.JobSort@6c63c5039b
  - lupin-mobile:lib.features.background_jobs.domain.job_format.sortJobs@2434cdb416
---
# Background jobs models

The job fields the [[background-jobs]] pane reads from `GET /api/jobs/summary`, and its sort order.

## What it does
- `JobState.parse` reads unknown, silent, failing, behind and healthy. Any other value is unknown.
- `JobEntry.fromJson` reads one job or one target of a job. `key` is the job id, or `job/target` for a target. `JobEntry.cronOnlyFrom` builds the row for a switch with no summary entry.
- `JobScanDebt`, `JobFixDebt` and `JobFreshness` hold the figures. `clearsDays` is a number with one decimal place, as the server sends it. `JobScanDebt` and `JobFixDebt` read their `points` through the same list reader as the other job lists, which skips an entry that does not parse.
- `JobsSummary` keeps the jobs, `callerIsOperator`, `generatedAt` and the count with reporting off.
- `sortJobs` with no key sorts by title, then target, ignoring case like the desktop. A `JobSort` by service, status or last run goes either way.

## Don't
- Don't turn a missing figure into zero. A field the server left out stays null.

## Invariants
- A target row carries no switch; only the job's own row does.
