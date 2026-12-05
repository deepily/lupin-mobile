---
capability: doc-lint-package
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.code_health_rules.lupin_root@b37c251435
  - lupin-mobile:tool.code_health_rules.load@4fb16e7b94
  - lupin-mobile:tool.lint_dart_docs.main@5d1f46fa9a
  - lupin-mobile:tool.lint_markdown.main@e95fd5079f
---
# Doc lint package

The Dart doc-comment and markdown rules are Lupin's, loaded from its `code_health` package. `tool/code_health_rules.py` loads them, and `tool/lint_dart_docs.py` and `tool/lint_markdown.py` are the entry points. Both gates call them: [[pre-commit-gate]] and [[merge-gate]]. [[markdown-gate]] uses the markdown rules directly.

## What it does
- `code_health_rules.load` imports `code_health.doc_lint` from Lupin's checkout and points the word list at `$LUPIN_ROOT/src/conf/`.
- `code_health_rules.lupin_root` reads `LUPIN_ROOT`.
- `lint_dart_docs.main` and `lint_markdown.main` call Lupin's `cli.run_linter` with that word list, so the linted repo needs no copy of it.

## Don't
- Don't copy Lupin's rule modules back into this repo. A rule change is made in Lupin, under `src/cosa/repo/doc_lint/`.
- Don't pass a directory to `lint_dart_docs.py`. It reads no files from one, so callers pass the file list.

## Invariants
- `LUPIN_ROOT` must be set, and `$LUPIN_ROOT/src` must be on `PYTHONPATH`. Without either, each entry point prints one line naming what to set and exits 2.
- Exit 2 is never read as a pass: the merge gate needs the linter's summary line, and the commit hook refuses any non-zero exit.
