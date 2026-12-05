#!/usr/bin/env python3
"""
Entry point for Lupin's markdown linter: python3 tool/lint_markdown.py [--json] [--strict] [--staged] [paths]

The rules come from Lupin's code_health package and the word list from $LUPIN_ROOT/src/conf/; see
tool/code_health_rules.py for what must be set. Exit 2 means the linter could not start.
"""

import os
import sys

sys.path.insert( 0, os.path.dirname( os.path.abspath( __file__ ) ) )

import code_health_rules


def main( argv=None, out=None ):
    """
    Lint the chosen markdown pages, reading the word list from the Lupin checkout.

    Requires:
        - argv is a list of arguments, or None for sys.argv[ 1: ]

    Ensures:
        - returns the exit code of Lupin's run_linter: 0, or 1 when --strict is given and findings remain
        - the report ends with the count of design paths not checked, when there are any

    Raises:
        - SystemExit with 2 when code_health cannot be loaded
    """
    doc_lint = code_health_rules.load()
    stats    = { "not_checked": [] }
    return doc_lint.cli.run_linter(
        "Lint markdown pages against the eight rules.", ( ".md", ),
        lambda path, source, root: doc_lint.md_lint.lint_source( path, source, root, stats ),
        sys.argv[ 1: ] if argv is None else argv, out,
        footer=lambda: f"Design paths not checked: {len( stats[ 'not_checked' ] )}\n" if stats[ "not_checked" ] else "",
        words_root=code_health_rules.lupin_root() )


if __name__ == "__main__":
    sys.exit( main() )
