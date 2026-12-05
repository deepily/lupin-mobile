---
capability: fixture-capture-scripts
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:src.scripts.capture-auth-fixtures.main@309d41e4b0
  - lupin-mobile:src.scripts.capture-broadcast-fixtures.main@e51c726b0d
  - lupin-mobile:src.scripts.capture-finished-tasks-fixtures.main@4236062348
  - lupin-mobile:src.scripts.capture-notifications-fixtures.main@0bcba4c61f
  - lupin-mobile:src.scripts.capture-tasks-fixtures.main@afa843f3df
  - lupin-mobile:src.scripts.capture-broadcast-fixtures.redact_sessions@ead8f3c35d
  - lupin-mobile:src.scripts.capture-jobs-fixtures.main@dfc244a17b
  - lupin-mobile:src.scripts.capture-jobs-fixtures.measure_shape@a73968627f
  - lupin-mobile:src.scripts.capture-jobs-fixtures.redact_emails@a73fcf9ad8
---
# Fixture capture scripts

Six scripts under `src/scripts/` call a running Lupin server and save real responses as fixtures. They use [[fixture-capture-lib]] and never run in the test suite. The seventh, for transcripts, is on [[transcript-capture-scripts]].

## What it does
- Each `capture-<domain>-fixtures.py` has a `main` that logs in, calls the domain's read routes, redacts and writes the files.
- The domains are auth, background jobs, broadcast, finished tasks, notifications and tasks.
- The login comes from the `LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL` and `_PASSWORD` variables. The server comes from `LUPIN_API_BASE_URL`.
- Exit codes are 0 written, 1 configuration error, 2 HTTP error and 3 unexpected shape or failed redaction.
- `redact_sessions` in the broadcast script replaces identity in the active-session roster, value for value.
- The jobs script replaces every email in a switch's `last_changed_by` with `fixture@example.com`. `measure_shape` writes `shape.json`, the counts the tests check the other files against.
- The finished-tasks script exists because nullable columns such as `reason` and `actor` need live data to show how often they are blank.

## Don't
- Don't capture the broadcast send route. It messages every live seat, so the broadcast script is read-only.
- Don't hand-write a fixture in place of a capture. The test then confirms the author's belief and nothing else.

## Invariants
- A script that cannot redact a token stops before it writes the file.
