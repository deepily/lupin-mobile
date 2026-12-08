"""Tests for the shared tool/ helpers in git_util.py."""

import os
import subprocess
import tempfile

import pytest

import build_marker_baseline as bm
import doc_coverage as dc
import git_util as gu


def test_both_baselines_use_the_shared_bucket():
    assert bm.bucket is gu.bucket
    assert dc.bucket is gu.bucket


@pytest.mark.parametrize( "path, expected", [
    ( "lib/features/queue/a.dart",                     ( "features", "features/queue" ) ),
    ( "lib/main.dart",                                 ( "(lib root)", None ) ),
    ( "lib/core/utils/a.dart",                         ( "core", None ) ),
    ( "/tmp/scratch/lib/features/queue/a.dart",        ( "features", "features/queue" ) ),
    ( "C:\\scratch\\lib\\services\\a.dart",            ( "services", None ) ),
    ( "test/unit/a_test.dart",                         ( "test", None ) ),
    ( "integration_test/a.dart",                       ( "(other)", None ) ),
] )
def test_bucket_files_repo_and_analyzer_paths_alike( path, expected ):
    assert gu.bucket( path ) == expected


def test_git_returns_stdout_and_raises_on_failure():
    root = tempfile.mkdtemp()
    subprocess.run( [ "git", "init", "-q" ], cwd=root, check=True )
    assert gu.git( root, "rev-parse", "--is-inside-work-tree" ).strip() == "true"
    with pytest.raises( RuntimeError, match="failed" ): gu.git( root, "rev-parse", "HEAD" )


def test_sha_is_short_head_or_empty_outside_a_repo():
    root = os.path.dirname( os.path.dirname( os.path.abspath( __file__ ) ) )
    full = gu.git( root, "rev-parse", "HEAD" ).strip()
    assert full.startswith( gu.sha( root ) ) and len( gu.sha( root ) ) >= 7
    assert gu.sha( tempfile.mkdtemp() ) == ""


def test_show_reads_a_file_at_a_commit_and_marks_an_absent_one():
    root = tempfile.mkdtemp()
    subprocess.run( [ "git", "init", "-q" ], cwd=root, check=True )
    with open( os.path.join( root, "a.txt" ), "w", encoding="utf-8" ) as f: f.write( "one\n" )
    with open( os.path.join( root, "empty.txt" ), "w", encoding="utf-8" ) as f: pass
    subprocess.run( [ "git", "add", "." ], cwd=root, check=True )
    subprocess.run( [ "git", "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "c" ], cwd=root, check=True )
    assert gu.show( root, "HEAD", "a.txt" ) == "one\n"
    assert gu.show( root, "HEAD", "empty.txt", missing=None ) == ""
    assert gu.show( root, "HEAD", "nope.txt" ) == ""
    assert gu.show( root, "HEAD", "nope.txt", missing=None ) is None
    assert gu.show( root, "no-such-ref", "a.txt", missing=None ) is None
