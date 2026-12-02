---
capability: doc-gates-and-baselines
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.doc_coverage.parse_machine@92b1f01605
  - lupin-mobile:tool.doc_coverage.bucket@bef63e5b00
  - lupin-mobile:tool.doc_coverage.tally@eb65d3d398
  - lupin-mobile:tool.doc_coverage.run_analyzer@275781aa11
  - lupin-mobile:tool.doc_coverage.sha@b3e05ff0d8
  - lupin-mobile:tool.doc_coverage.compare@6506358883
  - lupin-mobile:tool.doc_coverage.main@9849db052a
  - lupin-mobile:tool.check_doc_ignores.names_rule@7628a6ae25
  - lupin-mobile:tool.check_doc_ignores.reason_problem@74f87d52df
  - lupin-mobile:tool.check_doc_ignores.scan_file@08de25ebb4
  - lupin-mobile:tool.check_doc_ignores.dart_files@5a8a37e260
  - lupin-mobile:tool.check_doc_ignores.main@aae71497b6
  - lupin-mobile:tool.build_marker_baseline.bucket@9d54d6661b
  - lupin-mobile:tool.build_marker_baseline.measure@eea8426422
  - lupin-mobile:tool.build_marker_baseline.main@068a589c7f
  - lupin-mobile:tool.test_check_doc_ignores.run@9c28d82d13
  - lupin-mobile:tool.test_check_doc_ignores.CheckDocIgnoresTest@e986c8364f
---
# Doc gates and their baselines

Three scripts under `tool/` hold the doc-comment rules. Coverage and markers compare with a frozen baseline in `tool/data/`. The ignore gate has no baseline.

## What it does
- `doc_coverage.py` counts `public_member_api_docs` hits per `lib/` directory. `run_analyzer` copies `lib/` and the pubspec to a scratch folder and runs `dart analyze --format=machine` there with the rule on.
- `parse_machine` keeps the hits, `bucket` and `tally` count them, and `compare` lists each bucket that grew. `sha` returns the short HEAD sha. Exit 0 means not above baseline, 1 a bucket grew, 2 no baseline or no analyzer.
- `check_doc_ignores.py` refuses `ignore_for_file` of that rule anywhere, and refuses `ignore` of the rule without a reason after ` - `. `names_rule` decides whether a lint list names the rule. `reason_problem` judges the reason text, `scan_file` finds the ignores in one file and `dart_files` lists the files. Exit 0 is clean, 1 violations, 2 nothing to scan.
- `test_check_doc_ignores.py` tests that gate: `run` runs it over a temporary repo, and `CheckDocIgnoresTest` holds the cases.
- `build_marker_baseline.py` runs the vendored Dart doc linter over every tracked Dart file. `measure` tallies findings per directory and rule. `bucket` assigns the directory, and `main` prints the totals or, with `--write`, replaces `tool/data/doc_marker_baseline.json`.

## Don't
- Don't regenerate `doc_coverage_baseline.json` to tidy a stale bucket. The baseline is a frozen measurement, and `compare` reads only buckets in the current run.
- Don't accept a reason like `todo`, `later` or `obvious`. A reason names a fact.

## Invariants
- `doc_coverage.py` never touches the root `analysis_options.yaml`. The rule is switched on in the scratch copy.
- Each gate fails only when a number gets worse. See `src/docs/docstring-standard.md` for the rules.
