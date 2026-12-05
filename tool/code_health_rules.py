"""
Load Lupin's doc-lint rule modules from its code_health package, for every mobile tool that lints docs.

The package is not installed: it is imported from Lupin's checkout, so $LUPIN_ROOT/src must be on PYTHONPATH.
The word list behind the capitals rule is read from that same checkout, at $LUPIN_ROOT/src/conf/.

When the package cannot be imported, or LUPIN_ROOT is unset, the tool prints one line saying what to set and
exits CANNOT_RUN. That exit is never 0 and never 1, so no caller reads it as a pass or as a list of findings.
"""

import os
import sys

CANNOT_RUN = 2


def lupin_root():
    """
    Return the Lupin checkout that holds the code_health package and the word list.

    Requires:
        - nothing

    Ensures:
        - returns the value of LUPIN_ROOT when it is set and not blank
        - otherwise prints one line to stderr naming LUPIN_ROOT and exits CANNOT_RUN

    Raises:
        - SystemExit with CANNOT_RUN when LUPIN_ROOT is unset
    """
    root = os.environ.get( "LUPIN_ROOT", "" ).strip()
    if not root:
        print( "doc lint cannot run: LUPIN_ROOT is not set. Export LUPIN_ROOT=/path/to/lupin and put $LUPIN_ROOT/src on PYTHONPATH.", file=sys.stderr )
        sys.exit( CANNOT_RUN )
    return root


def load():
    """
    Import the code_health.doc_lint package and point its word list at the Lupin checkout.

    Requires:
        - nothing

    Ensures:
        - returns the code_health.doc_lint module; its rule modules are its attributes (dartdoc_lint, md_lint, cli, ...)
        - the word list is read from lupin_root(), not from the linted tree
        - when the package cannot be imported, prints one line naming code_health and PYTHONPATH and exits CANNOT_RUN

    Raises:
        - SystemExit with CANNOT_RUN when LUPIN_ROOT is unset or code_health cannot be imported
    """
    root = lupin_root()
    try:
        from code_health import doc_lint
    except ImportError as exc:
        print( f"doc lint cannot run: the code_health package cannot be imported ({exc}). "
               f"Put Lupin's src on PYTHONPATH: export PYTHONPATH={root}/src:$PYTHONPATH", file=sys.stderr )
        sys.exit( CANNOT_RUN )
    doc_lint.word_list.configure_root( root )
    return doc_lint
