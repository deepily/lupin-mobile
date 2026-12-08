"""
Shared helpers for the tool/ scripts: run git, read the short HEAD sha, read a file at a commit, bucket a lib/ path.

The merge gate, the markdown gate and the baseline builders import these, so each answer has one definition.
"""

import subprocess


def git( root, *args ):
    """
    Run one git command in the working tree and return its output.

    Requires:
        - root is a git working tree

    Ensures:
        - returns stdout as text, undecodable bytes replaced

    Raises:
        - RuntimeError naming the command and git's error when git exits non-zero
    """
    res = subprocess.run( [ "git", "-C", root, *args ], capture_output=True, text=True, encoding="utf-8", errors="replace" )
    if res.returncode != 0: raise RuntimeError( f"git {' '.join( args )} failed: {res.stderr.strip()}" )
    return res.stdout


def sha( root ):
    """
    Return the short sha of HEAD in root, for stamping a baseline file.

    Ensures:
        - returns the short sha, or an empty string when root is not a git working tree

    Raises:
        - nothing
    """
    return subprocess.run( [ "git", "rev-parse", "--short", "HEAD" ], cwd=root, capture_output=True, text=True ).stdout.strip()


def show( root, rev, path, missing="" ):
    """
    Read a file's text at a commit.

    Requires:
        - root is a git working tree; rev is a commit or ref in it; path is repo-relative

    Ensures:
        - returns the text at that commit
        - returns missing (default "") when the file does not exist there or the rev is unknown,
          so a caller that must tell an absent file from an empty one passes missing=None

    Raises:
        - nothing
    """
    p = subprocess.run( [ "git", "show", f"{rev}:{path}" ], cwd=root, capture_output=True, text=True )
    return p.stdout if p.returncode == 0 else missing


def bucket( path ):
    """
    Return ( top, feature_or_None ) for a Dart path, so both doc baselines count by the same folders.

    Requires:
        - path is repo-relative (lib/a/b.dart, test/a_test.dart) or an analyzer path holding a /lib/ segment

    Ensures:
        - top is "test" for a path under test/
        - otherwise, for a lib/ path, top is the first directory under lib/, or "(lib root)" for a file directly in lib/
        - feature is "features/<name>" for files under lib/features/<name>/, otherwise None
        - top is "(other)" for any other path

    Raises:
        - nothing
    """
    path = path.replace( "\\", "/" )
    if path.split( "/" )[ 0 ] == "test": return "test", None
    if path.startswith( "lib/" ): path = path[ 4: ]
    elif "/lib/" in path:         path = path.split( "/lib/", 1 )[ -1 ]
    else:                         return "(other)", None
    rel  = path.split( "/" )
    top  = rel[ 0 ] if len( rel ) > 1 else "(lib root)"
    feat = f"features/{rel[ 1 ]}" if top == "features" and len( rel ) > 2 else None
    return top, feat
