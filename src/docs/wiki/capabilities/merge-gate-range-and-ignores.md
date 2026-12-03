---
capability: merge-gate-range-and-ignores
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.merge_gate.strip_dart@39a35706e3
  - lupin-mobile:tool.merge_gate.comments_differ@4460df81c0
  - lupin-mobile:tool.git_util.git@289c945d5c
  - lupin-mobile:tool.merge_gate.resolve_range@67d12a8919
  - lupin-mobile:tool.merge_gate.changed_dart_files@aa3a812b65
  - lupin-mobile:tool.merge_gate.show@f44cb789f6
  - lupin-mobile:tool.merge_gate.range_commits@9ac6e1b332
  - lupin-mobile:tool.merge_gate.untracked_inputs@ddb8b3a72e
  - lupin-mobile:tool.merge_gate.limited@e099748136
  - lupin-mobile:tool.merge_gate.count_ignore_lines@e02f46fd33
  - lupin-mobile:tool.merge_gate.ignore_additions@e5c798e462
  - lupin-mobile:tool.merge_gate.ignore_files_changed@c782b7210b
  - lupin-mobile:tool.merge_gate.check_exclude_shape@49bf694563
  - lupin-mobile:tool.merge_gate.excluded_dart_files@3ea1ea40ce
  - lupin-mobile:tool.merge_gate.dart_roots@c677a84afb
  - lupin-mobile:tool.merge_gate.dart_roots_at@6dc72a25f9
  - lupin-mobile:tool.merge_gate.analyzer_config_files@a02a7a6e05
  - lupin-mobile:tool.merge_gate.gate_input_files@d0c7a44c45
---
# Merge gate range and ignores

How [[merge-gate]] reads the range and refuses changes that would hide analyzer errors.

## What it does
- `resolve_range` turns `--base`, `A..B` or one commit into a start and end sha, and the end must be HEAD.
- The start of the range is exported with `git archive` to a scratch folder, so the checkout is never touched.
- `untracked_inputs` lists untracked files the checks could read, and the gate refuses to run with any outside its allow list.
- `ignore_additions` and `ignore_files_changed` refuse a range that adds, edits or moves an analyzer ignore.
- `check_exclude_shape` and `excluded_dart_files` refuse a tracked file the analyzer never reads.
- `strip_dart` and `comments_differ` compare two versions of a file with comments removed.
