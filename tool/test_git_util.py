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
