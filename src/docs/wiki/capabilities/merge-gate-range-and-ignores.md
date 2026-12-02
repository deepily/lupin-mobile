---
capability: merge-gate-range-and-ignores
pin_algorithm: py3.13.x918c89/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.merge_gate.strip_dart@39a35706e3
  - lupin-mobile:tool.merge_gate.comments_differ@4460df81c0
  - lupin-mobile:tool.merge_gate.git@0e70ce492f
  - lupin-mobile:tool.merge_gate.resolve_range@21ef0200e8
  - lupin-mobile:tool.merge_gate.changed_dart_files@b82c883e78
  - lupin-mobile:tool.merge_gate.show@f44cb789f6
  - lupin-mobile:tool.merge_gate.range_commits@a8b853e7e2
  - lupin-mobile:tool.merge_gate.untracked_inputs@96084ad779
  - lupin-mobile:tool.merge_gate.limited@e099748136
  - lupin-mobile:tool.merge_gate.count_ignore_lines@e02f46fd33
  - lupin-mobile:tool.merge_gate.ignore_additions@e5c798e462
  - lupin-mobile:tool.merge_gate.ignore_files_changed@c782b7210b
  - lupin-mobile:tool.merge_gate.check_exclude_shape@49bf694563
  - lupin-mobile:tool.merge_gate.excluded_dart_files@b8907bda67
  - lupin-mobile:tool.merge_gate.dart_roots@c677a84afb
  - lupin-mobile:tool.merge_gate.dart_roots_at@a2d9c957b5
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
