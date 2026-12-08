---
capability: pre-commit-markdown-step-tests
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins: []
---
# Pre-commit markdown step tests

`tool/test_blocking_markdown_gate.py` tests the markdown step of [[pre-commit-gate]] in temporary git repos.

## What it does
- `make_repo` builds a repo that holds the gate and the staged pages. `overwrite_tool` swaps the gate for a stub.
- `run_main_with_dart_checks_passing` stubs every Dart check, so only the markdown step can refuse.
- A finding, a missing tool, a tool that cannot start, a crash, an exit above 1 and a hang each refuse the commit.
- A hung tool is stopped together with the processes it started.
- On a record-lines page only the staged lines are refused.
