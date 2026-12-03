---
capability: doc-lint-package
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.doc_lint.dartdoc_lint.doc_comment_lines@64cbf3718d
  - lupin-mobile:tool.doc_lint.dartdoc_lint.doc_blocks@9e37dd2edf
  - lupin-mobile:tool.doc_lint.dartdoc_lint.lint_source@0bc05491f8
  - lupin-mobile:tool.doc_lint.dartdoc_lint.main@c78f7a09b8
  - lupin-mobile:tool.doc_lint.cli.in_scope@2ace35ed53
  - lupin-mobile:tool.doc_lint.cli.tracked_files@bc95e19325
  - lupin-mobile:tool.doc_lint.cli.build_parser@99822c5036
  - lupin-mobile:tool.doc_lint.cli.run_linter@190ca7db58
  - lupin-mobile:tool.doc_lint.changed_ranges.parse_diff_ranges@52e5e25c73
  - lupin-mobile:tool.doc_lint.changed_ranges.changed_line_ranges@12485e9958
  - lupin-mobile:tool.doc_lint.changed_ranges.in_ranges@dc49804a58
  - lupin-mobile:tool.doc_lint.changed_ranges.filter_findings@17cdee1728
---
# Doc lint package

`tool/doc_lint/` is a vendored copy of lupin's Dart doc-comment and markdown linters. `tool/lint_dart_docs.py` and `tool/lint_markdown.py` are its entry points. Both gates call it: [[pre-commit-gate]] and [[merge-gate]]. Detail pages: [[doc-lint-text-rules]], [[doc-lint-markdown]].

## What it does
- `dartdoc_lint.doc_comment_lines` finds `///` lines with a small lexer that skips string literals. `doc_blocks` groups them into blocks, and `lint_source` lints one file.
- `cli.run_linter` gives every linter three modes: `--report`, `--changed` and `--strict`. `build_parser` is the shared parser.
- `in_scope` says whether a path falls under the documentation standard, and `tracked_files` lists the tracked files with a suffix.
- `changed_ranges.parse_diff_ranges` and `changed_line_ranges` read the touched lines from git. `filter_findings` keeps only findings on those lines, and `in_ranges` tests one line.

## Don't
- Don't edit the vendored modules here first. The source is lupin's linter, and `VENDORED.md` names the sha.
- Don't pass a directory to `lint_dart_docs.py`. It reads no files from one, so callers pass the file list.

## Invariants
- The package uses the standard library only. It needs no lupin checkout and no `LUPIN_ROOT`.
