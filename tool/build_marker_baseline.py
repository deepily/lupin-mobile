#!/usr/bin/env python3
"""
Capture the doc-marker baseline: findings of Lupin's Dart doc linter (code_health) per directory and rule.

Run from the repo root: python3 tool/build_marker_baseline.py [--write]
Without --write it prints the totals; with --write it replaces tool/data/doc_marker_baseline.json.
The shape follows doc_coverage_baseline.json, plus by_rule and a files_with_findings count.
"""

import io
import json
import os
import sys

TOOL = os.path.dirname( os.path.abspath( __file__ ) )
sys.path.insert( 0, TOOL )

import code_health_rules
from git_util import bucket, git
from lint_dart_docs import main as lint_main

ROOT     = os.path.dirname( TOOL )
BASELINE = os.path.join( TOOL, "data", "doc_marker_baseline.json" )


def measure():
    """
    Lint every tracked Dart file and tally the findings.

    Requires:
        - the working directory tree at ROOT is a git checkout

    Ensures:
        - returns { total, files_with_findings, by_top, by_feature, by_rule }, keys sorted

    Raises:
        - ValueError when the linter's JSON cannot be parsed
    """
    out = io.StringIO()
    lint_main( [ "--json", "--repo-root", ROOT ], out )
    found = json.loads( out.getvalue() )
    tops, feats, rules = {}, {}, {}
    for f in found:
        top, feat = bucket( f[ "path" ] )
        tops[ top ]       = tops.get( top, 0 ) + 1
        rules[ f[ "rule" ] ] = rules.get( f[ "rule" ], 0 ) + 1
        if feat: feats[ feat ] = feats.get( feat, 0 ) + 1
    return {
        "total"               : len( found ),
        "files_with_findings" : len( { f[ "path" ] for f in found } ),
        "by_top"              : dict( sorted( tops.items() ) ),
        "by_feature"          : dict( sorted( feats.items() ) ),
        "by_rule"             : dict( sorted( rules.items(), key=lambda kv: -kv[ 1 ] ) ),
    }


def main( argv ):
    """
    Print the totals, or write the baseline file with --write.

    Requires:
        - argv is the argument list after the program name

    Ensures:
        - returns 0

    Raises:
        - RuntimeError when git cannot name the current sha
    """
    head  = git( ROOT, "rev-parse", "--short", "HEAD" ).strip()
    lupin = git( code_health_rules.lupin_root(), "rev-parse", "--short", "HEAD" ).strip()
    now   = measure()
    if "--write" in argv:
        with open( BASELINE, "w" ) as handle: json.dump( { "_captured_at_sha": head, "tool": f"code_health.doc_lint (lupin {lupin})", **now }, handle, indent=2 )
        print( f"WROTE {BASELINE}" )
    print( json.dumps( now, indent=2 ) )
    return 0


if __name__ == "__main__":
    sys.exit( main( sys.argv[ 1: ] ) )
