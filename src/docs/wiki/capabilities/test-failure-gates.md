---
capability: test-failure-gates
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.check_test_failures.read_run_ids@8e859ba5e5
  - lupin-mobile:tool.check_test_failures.read_run@65f405900a
  - lupin-mobile:tool.git_util.sha@6cd524e0fb
  - lupin-mobile:tool.check_test_failures.build@14930ae62d
  - lupin-mobile:tool.check_test_failures.check@bdbf06ca49
  - lupin-mobile:tool.build_ac_g2_baseline.rel@757e66ad4a
  - lupin-mobile:tool.build_ac_g2_baseline.ids@8f07c018b8
---
# Test failure gates

Two scripts under `tool/` read `flutter test --reporter json`. One fails on a new failing test, and one records the set of passing tests so none can vanish.

## What it does
- `check_test_failures.py` fails on a test that fails and is not in `tool/data/test_failures_baseline.json`. `read_run_ids` and `read_run` parse one run.
- Both raise `ValueError` when no test finished, because a crashed run proves nothing. A skipped test is neither passed nor failed.
- `build` writes the baseline from several runs at one sha. It splits the failures into always-failing and sometimes-failing ids. `sha` from `tool/git_util.py` stamps it.
- A new failure counts only when it fails in the first run and in the re-run. `check` returns 3 when it was seen once and a re-run is needed.
- `check` returns 1 when the re-run confirms the failure and 2 for a bad baseline or input. Exit 0 means no new failure.
- `build_ac_g2_baseline.py` records the set of passing test ids, not a count. A count cannot see a deletion masked by new tests.
- It runs at import: it reads a JSON run and writes the fixture. `rel` makes a path relative to the working directory.
- `ids` builds `<suite path>::<test name>` ids, so a rename reads as one removal and one addition.

## Don't
- Don't use `flutter test`'s exit code as the verdict. It is non-zero whenever anything failed, so the gates read the event stream.
- Don't build the passing-set baseline long after its capture without passing the sha. It stamps HEAD at build time, which may be a tree the capture never measured.

## Invariants
- Ids are `<path relative to the repo root>::<test name>`. A suite that fails to load is a failure, with id `<path>::(loading)`.
- A skipped test is never counted as a pass.
