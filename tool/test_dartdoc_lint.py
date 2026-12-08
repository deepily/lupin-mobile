"""
Tests for the Dart doc linter entry point (tool/lint_dart_docs.py over Lupin's code_health package). Run: pytest tool/test_dartdoc_lint.py

The positive control is a block that must yield a named finding; the clean block must yield none. The linted
repos hold no word list, so the list must come from $LUPIN_ROOT. A missing package or LUPIN_ROOT must exit 2
with one plain line, never a traceback.
"""

import io
import json
import os
import subprocess
import sys

TOOL = os.path.dirname( os.path.abspath( __file__ ) )
sys.path.insert( 0, TOOL )

import code_health_rules
from lint_dart_docs import main

DOC_LINT    = code_health_rules.load()
lint_source = DOC_LINT.dartdoc_lint.lint_source

BAD_BLOCK   = "/// Never call this twice.\n/// The value is NEVER cached.\nint f() => 1;\n"
CLEAN_BLOCK = "/// Returns the cached count.\n///\n/// The count resets when the queue is cleared.\nint g() => 1;\n"


def bad_repo( tmp_path ):
    """A git repo holding one staged Dart file with a capitals finding, and no word list."""
    repo = tmp_path / "r"
    ( repo / "lib" ).mkdir( parents=True )
    ( repo / "lib" / "bad.dart" ).write_text( BAD_BLOCK )
    subprocess.run( [ "git", "-C", str( repo ), "init", "-q" ], check=True )
    subprocess.run( [ "git", "-C", str( repo ), "add", "." ], check=True )
    return repo


def run_entry_point( repo, env ):
    """Run tool/lint_dart_docs.py --json over repo in a fresh interpreter with the given environment."""
    return subprocess.run( [ sys.executable, os.path.join( TOOL, "lint_dart_docs.py" ), "--json", "--repo-root", str( repo ) ],
                           capture_output=True, text=True, env=env, cwd=str( repo.parent ) )


def test_rules_and_word_list_come_from_the_lupin_checkout():
    """The rule module is Lupin's, and the word list is read from under LUPIN_ROOT."""
    assert DOC_LINT.__name__ == "code_health.doc_lint"
    assert "never" in DOC_LINT.word_list.default_words()
    # A checkout that ran the old copy may keep an ignored __pycache__ there; only source files count.
    copy = os.path.join( TOOL, "doc_lint" )
    assert not [ f for _, _, files in os.walk( copy ) for f in files if f.endswith( ".py" ) ]


def test_positive_control_names_caps_finding():
    """A lowercase-word in capitals must produce a finding named caps."""
    findings = lint_source( "lib/a.dart", BAD_BLOCK )
    assert [ f.rule for f in findings ] == [ "caps" ]
    assert findings[ 0 ].line == 2


def test_clean_block_yields_nothing():
    """The negative control: ordinary prose produces no finding."""
    assert lint_source( "lib/a.dart", CLEAN_BLOCK ) == []


def test_entry_point_lints_a_repo_that_holds_no_word_list( tmp_path ):
    """Whole entry point in a fresh interpreter; the linted repo has no src/conf/."""
    repo = bad_repo( tmp_path )
    ( repo / "lib" / "ok.dart" ).write_text( CLEAN_BLOCK )
    subprocess.run( [ "git", "-C", str( repo ), "add", "." ], check=True )
    res = run_entry_point( repo, dict( os.environ ) )
    assert res.returncode == 0, res.stderr
    found = json.loads( res.stdout )
    assert [ ( f[ "path" ], f[ "rule" ] ) for f in found ] == [ ( "lib/bad.dart", "caps" ) ]


def test_missing_code_health_exits_2_naming_the_package_and_pythonpath( tmp_path ):
    """With Lupin's src off the import path the linter stops with one plain line, not a traceback."""
    env = dict( os.environ, PYTHONPATH="" )
    res = run_entry_point( bad_repo( tmp_path ), env )
    assert res.returncode == 2
    assert "code_health" in res.stderr and "PYTHONPATH" in res.stderr
    assert "Traceback" not in res.stderr


def test_unset_lupin_root_exits_2_naming_it( tmp_path ):
    """With LUPIN_ROOT unset there is no word list to read, so the linter refuses to start."""
    env = { k: v for k, v in os.environ.items() if k != "LUPIN_ROOT" }
    res = run_entry_point( bad_repo( tmp_path ), env )
    assert res.returncode == 2
    assert "LUPIN_ROOT" in res.stderr and "Traceback" not in res.stderr


def test_strict_exit_code( tmp_path ):
    """--strict returns 1 when a finding remains."""
    repo = tmp_path / "r"
    ( repo / "lib" ).mkdir( parents=True )
    ( repo / "lib" / "bad.dart" ).write_text( BAD_BLOCK )
    subprocess.run( [ "git", "-C", str( repo ), "init", "-q" ], check=True )
    subprocess.run( [ "git", "-C", str( repo ), "add", "." ], check=True )
    assert main( [ "--strict", "--repo-root", str( repo ) ], io.StringIO() ) == 1
