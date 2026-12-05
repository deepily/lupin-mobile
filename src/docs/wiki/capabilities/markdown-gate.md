---
capability: markdown-gate
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.markdown_gate.ScopeError@6cf04239c0
  - lupin-mobile:tool.markdown_gate.parse_scope@770acf44c2
  - lupin-mobile:tool.markdown_gate.load_scope@87215a4a38
  - lupin-mobile:tool.markdown_gate.class_of@dd21e018e0
  - lupin-mobile:tool.markdown_gate.apply_class@30c31e86d1
  - lupin-mobile:tool.markdown_gate.waivers@7e1198c92b
  - lupin-mobile:tool.git_util.git@289c945d5c
  - lupin-mobile:tool.markdown_gate.changed_pages@a6b80e7314
  - lupin-mobile:tool.markdown_gate.markdown_paths@edb1bc5e17
  - lupin-mobile:tool.markdown_gate.read_page@e808a8b910
  - lupin-mobile:tool.markdown_gate.collect@fa3affc574
  - lupin-mobile:tool.markdown_gate.main@cca2ed4ee3
---
# Markdown gate

`tool/markdown_gate.py` refuses a markdown page that breaks the documentation standard. It runs Lupin's markdown rules, see [[doc-lint-package]], and keeps the findings each page's class is held to.

## What it does
- `--staged` checks the staged pages for [[pre-commit-gate]]. `--base <ref>` checks every tracked page and the lines changed since the ref, for [[merge-gate]].
- `load_scope` and `parse_scope` read `tool/data/markdown_scope.txt`. A bad file raises `ScopeError`.
- `class_of` picks a page's class, and the longest matching entry wins. A page with no entry is a reference page.
- The classes are reference, record, record-lines, warn and exempt. `apply_class` keeps the findings the class is held to.
- `changed_pages` asks git which pages and lines changed. `markdown_paths` lists the files, and `read_page` reads one.
- `waivers` reads same-line `doc-lint: waive <rule> -- <reason>` comments. A waiver drops one rule on one line.
- `collect` gathers the refused and the warned findings, and `main` prints them with a total.

## Invariants
- Exit 0 means nothing refused, 1 at least one refused finding, and 2 a bad scope file.
