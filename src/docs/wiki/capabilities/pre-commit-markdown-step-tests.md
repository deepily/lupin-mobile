---
capability: pre-commit-markdown-step-tests
pin_algorithm: py3.13.x918c89/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.test_blocking_markdown_gate.make_repo@eb1e0567bf
  - lupin-mobile:tool.test_blocking_markdown_gate.run_main_with_dart_checks_passing@5306fc6e74
  - lupin-mobile:tool.test_blocking_markdown_gate.overwrite_tool@3297d81a1e
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_staged_page_with_findings_refuses_the_commit@0faa8e6034
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_clean_staged_page_passes@05629d9b75
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_missing_tool_refuses_the_commit_with_one_line_naming_the_cause@574f8d4406
  - lupin-mobile:tool.test_blocking_markdown_gate.test_an_interpreter_that_cannot_start_refuses_the_commit@0ebf7cebba
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_tool_that_crashes_refuses_the_commit@10a6bdb5e4
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_tool_that_exits_above_one_refuses_the_commit_and_names_the_code@79c1181868
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_tool_that_hangs_is_stopped_and_the_commit_is_refused@62b9b6f6b5
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_hung_tool_is_stopped_together_with_the_processes_it_started@9a8cac939e
  - lupin-mobile:tool.test_blocking_markdown_gate.test_the_markdown_step_blocks_on_its_own_when_the_dart_checks_pass@a008d0d241
  - lupin-mobile:tool.test_blocking_markdown_gate.test_a_dart_check_still_blocks_with_the_markdown_step_clean@523bcdc2da
  - lupin-mobile:tool.test_blocking_markdown_gate.test_only_staged_lines_of_a_record_lines_page_are_refused@bd28cd4bcf
  - lupin-mobile:tool.test_blocking_markdown_gate.test_the_gate_runs_with_this_repository_as_its_root@aab6e24355
  - lupin-mobile:tool.test_blocking_markdown_gate.test_the_committed_hook_runs_the_gate@f9ac3e1650
  - lupin-mobile:tool.test_blocking_markdown_gate.test_the_decisions_record_refuses_a_new_long_line_and_keeps_an_old_one@c6ffef29c8
---
# Pre-commit markdown step tests

`tool/test_blocking_markdown_gate.py` tests the markdown step of [[pre-commit-gate]] in temporary git repos.

## What it does
- `make_repo` builds a repo that holds the gate and the staged pages. `overwrite_tool` swaps the gate for a stub.
- `run_main_with_dart_checks_passing` stubs every Dart check, so only the markdown step can refuse.
- A finding, a missing tool, a tool that cannot start, a crash, an exit above 1 and a hang each refuse the commit.
- A hung tool is stopped together with the processes it started.
- On a record-lines page only the staged lines are refused.
