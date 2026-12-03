---
capability: doc-lint-text-rules
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.doc_lint.text_rules.line_of_offset@925672db9f
  - lupin-mobile:tool.doc_lint.text_rules.summary_findings@3622c7c291
  - lupin-mobile:tool.doc_lint.text_rules.preface_findings@f1311659ee
  - lupin-mobile:tool.doc_lint.text_rules.prose_lines@271712bb62
  - lupin-mobile:tool.doc_lint.text_rules.sentence_findings@d31b965bbd
  - lupin-mobile:tool.doc_lint.text_rules.emphasis_findings@056b68cb4c
  - lupin-mobile:tool.doc_lint.text_rules.rhetoric_findings@9e6ba029d0
  - lupin-mobile:tool.doc_lint.text_rules.defined_labels@2e133170e1
  - lupin-mobile:tool.doc_lint.text_rules.defined_steps@d52d3f3897
  - lupin-mobile:tool.doc_lint.text_rules.is_config_key_match@00cb0287ca
  - lupin-mobile:tool.doc_lint.text_rules.reference_findings@70287f5078
  - lupin-mobile:tool.doc_lint.text_rules.contract_item_lines@9a4668a8b9
  - lupin-mobile:tool.doc_lint.text_rules.do_not_starts@ee26acbb5a
  - lupin-mobile:tool.doc_lint.text_rules.history_findings@4855a8dc13
  - lupin-mobile:tool.doc_lint.text_rules.lint_text@b3cd1dcfa1
  - lupin-mobile:tool.doc_lint.word_list.load_words@06e082a2cf
  - lupin-mobile:tool.doc_lint.word_list.default_words@5095ccfa16
---
# Doc lint text rules

The prose rules that the Dart and markdown linters of [[doc-lint-package]] share. One module serves both, so the two cannot drift.

## What it does
- `lint_text` runs every rule over one docstring, doc block or page. `prose_lines` yields the prose lines, and `line_of_offset` maps a character offset to a line.
- `summary_findings` and `preface_findings` cap the summary and the prose before the first contract header.
- `sentence_findings` refuses a sentence of more than 25 words. `emphasis_findings` refuses emphasis in capitals and emphasis glyphs.
- `rhetoric_findings` refuses phrases from the frozen tic list. `reference_findings` refuses a reference with no path beside it.
- `defined_labels`, `defined_steps` and `is_config_key_match` keep a label the text defines itself from reading as a bare reference.
- `history_findings` keeps text to current state, and `do_not_starts` finds orders aimed at a model. `contract_item_lines` finds the lines inside a contract section.
- `word_list.default_words` reads the English word list from `tool/data/`, once per process. `load_words` reads one list.
