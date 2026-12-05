---
capability: pre-commit-gate
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.pre_commit_gate.all_swept_dirs@ed618bdc9f
  - lupin-mobile:tool.pre_commit_gate.swept_dirs@111f744287
  - lupin-mobile:tool.pre_commit_gate.left_out_dirs@b091e9985c
  - lupin-mobile:tool.pre_commit_gate.touched_dirs@c28ee6af44
  - lupin-mobile:tool.pre_commit_gate.ref_list@79dd975d16
  - lupin-mobile:tool.pre_commit_gate.list_entries@809d433f00
  - lupin-mobile:tool.pre_commit_gate.effective_lists@c2e5b5ffbf
  - lupin-mobile:tool.pre_commit_gate.listed_but_missing@639b764407
  - lupin-mobile:tool.pre_commit_gate.merge_base@0649622f3b
  - lupin-mobile:tool.pre_commit_gate.partition_touched@a1c4145743
  - lupin-mobile:tool.pre_commit_gate.staged_paths@a0fe8eb88f
  - lupin-mobile:tool.pre_commit_gate.dart_cmd@c41c9416c6
  - lupin-mobile:tool.pre_commit_gate.missing_doc_findings@9378b6c9d3
  - lupin-mobile:tool.pre_commit_gate.check_docs@fda115926f
  - lupin-mobile:tool.pre_commit_gate.exempt_dirs@3a52aabbaf
  - lupin-mobile:tool.pre_commit_gate.strict_dirs@f2d1cebf04
  - lupin-mobile:tool.pre_commit_gate.comment_segments@f0d77c8a21
  - lupin-mobile:tool.pre_commit_gate.options_lines@d4cc79d2fe
  - lupin-mobile:tool.pre_commit_gate.options_problems@fb8cae6e93
  - lupin-mobile:tool.pre_commit_gate.strict_config_problems@1c1786b5b4
  - lupin-mobile:tool.pre_commit_gate.strict_findings@bcdc4653a3
  - lupin-mobile:tool.pre_commit_gate.check_strict@84dbadbbd1
  - lupin-mobile:tool.pre_commit_gate.run_check@c159795a11
  - lupin-mobile:tool.pre_commit_gate.block_check@66c8356c49
  - lupin-mobile:tool.pre_commit_gate.main@7609566641
---
# Pre-commit gate

`tool/pre_commit_gate.py` is the commit hook for the documentation standard. Tests: [[pre-commit-markdown-step-tests]].

## What it does
- It runs the doc linter on staged lines, the ignore gate, two analyzer passes and the [[markdown-gate]].
- `effective_lists` reads `gated_dirs.txt` and `strict_exempt.txt` at the merge base, so a commit cannot loosen its own gate.
- `check_docs` fails only on missing doc comments. `check_strict` fails on any finding in a strict folder.
- `block_check` refuses the commit for a finding, a missing tool, a crash or a run over 120 seconds.
- Exit 0 means every check passed, and 1 means at least one failed.
