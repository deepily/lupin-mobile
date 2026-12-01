---
capability: transcript-capture-scripts
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:src.scripts._ws_capture.WsCaptureError@fca26a1bae
  - lupin-mobile:src.scripts._ws_capture.AdminRefused@bf8675d093
  - lupin-mobile:src.scripts._ws_capture.NoQualifyingFrame@b1d70feba4
  - lupin-mobile:src.scripts._ws_capture.envelope_reasons@ee7e4875ac
  - lupin-mobile:src.scripts._ws_capture.mixed_kinds_reasons@56b514e498
  - lupin-mobile:src.scripts._ws_capture.thinking_reasons@fc4abbcf9d
  - lupin-mobile:src.scripts._ws_capture.state_refused_reasons@bbaf843901
  - lupin-mobile:src.scripts._ws_capture.TranscriptFrameCollector@8436e86edc
  - lupin-mobile:src.scripts._ws_capture.capture_frames@21f890a557
  - lupin-mobile:src.scripts._ws_capture.frames_of@5a544bbf89
  - lupin-mobile:src.scripts.capture-transcript-fixtures.capture_backlog_403@8f87a701b1
  - lupin-mobile:src.scripts.capture-transcript-fixtures.capture_fleet_state@ce040f85a9
  - lupin-mobile:src.scripts.capture-transcript-fixtures.capture_roster@25821cf379
  - lupin-mobile:src.scripts.capture-transcript-fixtures.write_joined_pair@c95bca62ea
  - lupin-mobile:src.scripts.capture-transcript-fixtures.capture_ws_frames@1a8fe6e9d4
  - lupin-mobile:src.scripts.capture-transcript-fixtures.main@b255b6258a
  - lupin-mobile:src.scripts.capture-transcript-fixtures.read_admin_login@1bb1c9a220
---
# Transcript capture scripts

`capture-transcript-fixtures.py` saves six real transcript fixtures for the captured widget tests. `_ws_capture.py` is its WebSocket half. See [[live-transcript]] and [[fixture-capture-lib]].

## What it does
- `capture_roster` and `capture_fleet_state` return raw bodies. `write_joined_pair` redacts the pair under one alias map, so the two files agree.
- `capture_backlog_403` saves the real refusal body of a non-administrator. `capture_ws_frames` saves three frames: mixed kinds, thinking and a refused state. `read_admin_login` reads the administrator login from the environment, and `main` runs all six captures.
- `TranscriptFrameCollector` is pure: it takes decoded frames and an injected clock. The first frame starts a settle clock, and `select` returns the first frame that meets a rule.
- Each `*_reasons` function says why a frame does not qualify: its own session id and offset, mixed kinds, thinking, or a refused state.
- `select` raises `NoQualifyingFrame` when none fits. `capture_frames` connects, watches one seat and feeds the collector. `frames_of` filters by type.
- An administrator refusal raises `AdminRefused`. Any other capture failure raises `WsCaptureError`.

## Don't
- Don't merge frames in the collector. A fixture needs one frame that satisfies the rule alone.
- Don't import `_ws_capture` from the REST scripts. Nothing there needs the `websockets` package.

## Invariants
- The collector does no I/O.
