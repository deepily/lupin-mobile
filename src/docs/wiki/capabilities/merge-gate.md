---
capability: merge-gate
pin_algorithm: py3.13.x918c89/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.merge_gate.parse_errors@9d9337c904
  - lupin-mobile:tool.merge_gate.new_errors@e217746be1
  - lupin-mobile:tool.merge_gate.missing_tools@efafd17c74
  - lupin-mobile:tool.merge_gate.run_logged@0f41a9d99b
  - lupin-mobile:tool.merge_gate.analyze_machine@6696f812bc
  - lupin-mobile:tool.merge_gate.analyzer_failure@38ae3ac1fe
  - lupin-mobile:tool.merge_gate.range_label@6f7b9bd109
  - lupin-mobile:tool.merge_gate.check_analyzer@93d8bb13bb
  - lupin-mobile:tool.merge_gate.docs_gate_cmd@a0e531d028
  - lupin-mobile:tool.merge_gate.tracked_lib_dart@2c8d842a9f
  - lupin-mobile:tool.merge_gate.markdown_gate_cmd@dd9ee6235e
  - lupin-mobile:tool.merge_gate.check_doc_lint@500f6e61f6
  - lupin-mobile:tool.merge_gate.check_comments_only@c997740a5e
  - lupin-mobile:tool.merge_gate.check_suite@3e68b3b268
  - lupin-mobile:tool.merge_gate.verdict@dd961fc2ca
  - lupin-mobile:tool.merge_gate.report@b90c30f4f4
  - lupin-mobile:tool.merge_gate.main@5329a49b53
---
# Merge gate

`tool/merge_gate.py` is the manager's check before a worker's commits merge. It runs every check on the range that ends at HEAD and prints one verdict line. Range and ignore rules: [[merge-gate-range-and-ignores]].

## What it does
- `check_analyzer` fails on any new analyzer error. `analyze_machine` runs the analyzer and `new_errors` diffs the counts from `parse_errors`.
- `docs_gate_cmd` and `markdown_gate_cmd` build two rows, see [[markdown-gate]]. `check_doc_lint` lints every tracked file under `lib/`.
- `check_suite` runs the suite and judges it with [[test-failure-gates]]. `check_comments_only` backs `--comments-only`.
- `verdict` gives Fail when a check failed, Quick when one was skipped, then a pass with or without a warning.
- `report` prints the verdict line, one line per check and the log folder. `missing_tools` makes it refuse to run.
