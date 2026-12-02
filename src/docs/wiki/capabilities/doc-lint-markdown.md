---
capability: doc-lint-markdown
pin_algorithm: py3.13.x918c89/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:tool.doc_lint.md_lint.blank_fences@90b46154af
  - lupin-mobile:tool.doc_lint.md_lint.blank_non_prose@7e3671f614
  - lupin-mobile:tool.doc_lint.md_lint.template_findings@8daf7fa45d
  - lupin-mobile:tool.doc_lint.md_lint.sibling_paths@c3d0846f6e
  - lupin-mobile:tool.doc_lint.md_lint.sibling_resolved@7e0007822e
  - lupin-mobile:tool.doc_lint.md_lint.lint_source@dd8cbd5553
  - lupin-mobile:tool.doc_lint.md_lint.page_rates@686541f8c2
  - lupin-mobile:tool.doc_lint.md_lint.main@3d4c1e198a
  - lupin-mobile:tool.doc_lint.links.markdown_link_findings@e7d1f55ecb
  - lupin-mobile:tool.doc_lint.links.is_outside_root@519e60a957
  - lupin-mobile:tool.doc_lint.links.design_path_findings@91b3575cbd
  - lupin-mobile:tool.doc_lint.marker_counts.blank_code@e2ddc46198
  - lupin-mobile:tool.doc_lint.marker_counts.strip_markdown@91d84ac20f
  - lupin-mobile:tool.doc_lint.marker_counts.link_target_of_label@35a7ac216e
  - lupin-mobile:tool.doc_lint.marker_counts.is_section_ref_resolved@9e648668f6
  - lupin-mobile:tool.doc_lint.marker_counts.bare_section_refs@65162ec5ae
  - lupin-mobile:tool.doc_lint.marker_counts.caps_words@be125a1aed
  - lupin-mobile:tool.doc_lint.marker_counts.count_markers@15d6adc538
  - lupin-mobile:tool.doc_lint.marker_counts.rates_per_thousand@65862d90bc
  - lupin-mobile:tool.doc_lint.marker_counts.add_counts@a8b7284b8c
  - lupin-mobile:tool.doc_lint.marker_counts.empty_counts@a4fcbacde2
---
# Doc lint markdown

The markdown half of [[doc-lint-package]]: the page linter, the link check and the marker counts.

## What it does
- `md_lint.lint_source` lints one page. `blank_non_prose` and `blank_fences` blank front matter, code and comments first.
- `template_findings` checks the length caps: a capability page has at most 40 lines, pins included.
- `sibling_paths` and `sibling_resolved` let one part of a split page resolve a bare reference made in another.
- `links.markdown_link_findings` reports a relative link whose file is missing. `design_path_findings` does the same for `Design:` paths, unless `is_outside_root` says the path cannot be judged.
- `marker_counts.count_markers` counts six marker columns, and `rates_per_thousand` turns them into rates. `page_rates` gives one page's rates for [[doc-gates-and-baselines]].
