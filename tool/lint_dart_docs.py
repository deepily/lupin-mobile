#!/usr/bin/env python3
"""
Entry point for Lupin's Dart doc linter: python3 tool/lint_dart_docs.py [--json] [--strict] [--staged] [paths]

The rules come from Lupin's code_health package and the word list from $LUPIN_ROOT/src/conf/; see
tool/code_health_rules.py for what must be set. Exit 2 means the linter could not start.
"""

import os
import sys

sys.path.insert( 0, os.path.dirname( os.path.abspath( __file__ ) ) )

import code_health_rules


def main( argv=None, out=None ):
    """
    Lint the chosen Dart files, reading the word list from the Lupin checkout.

    Requires:
        - argv is a list of arguments, or None for sys.argv[ 1: ]

    Ensures:
        - returns the exit code of Lupin's run_linter: 0, or 1 when --strict is given and findings remain

    Raises:
        - SystemExit with 2 when code_health cannot be loaded
    """
    doc_lint = code_health_rules.load()
    return doc_lint.cli.run_linter( "Lint Dart doc comments against the eight rules.", ( ".dart", ), doc_lint.dartdoc_lint.lint_source,
                                    sys.argv[ 1: ] if argv is None else argv, out, words_root=code_health_rules.lupin_root() )


if __name__ == "__main__":
    sys.exit( main() )
