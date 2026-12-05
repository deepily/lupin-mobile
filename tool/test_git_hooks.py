#!/usr/bin/env python3
"""Test tool/install-git-hooks.sh and tool/hooks/*-chain.sh in a scratch clone — run: python3 -m pytest tool/test_git_hooks.py

Each test clones this checkout's HEAD into a temp folder, so the real hooks folder is never touched.
The tests that need Lupin's installer and code-health chain, or the branch guard installer, skip when
LUPIN_ROOT or PLANNING_IS_PROMPTING_ROOT is unset.
"""
import os, shutil, subprocess, tempfile, unittest

HERE        = os.path.dirname( os.path.abspath( __file__ ) )
ROOT        = os.path.dirname( HERE )
LUPIN_ROOT  = os.environ.get( "LUPIN_ROOT", "" )
PIP_ROOT    = os.environ.get( "PLANNING_IS_PROMPTING_ROOT", "" )
GUARD       = os.path.join( PIP_ROOT, "workflow", "scripts", "branch_guard.py" )
HAVE_LUPIN  = bool( LUPIN_ROOT ) and os.path.isfile( os.path.join( LUPIN_ROOT, "src", "scripts", "install-git-hooks.sh" ) )
IDENT       = [ "-c", "user.name=probe", "-c", "user.email=probe@example.invalid" ]


def run( args, cwd, env=None ):
    """Run a command and return the CompletedProcess, output captured as text."""
    return subprocess.run( args, cwd=cwd, env=env, capture_output=True, text=True )


def clone_head():
    """Clone HEAD of this checkout into a temp folder (core.hooksPath set as the old install left it) and return the clone's root."""
    clone = os.path.join( tempfile.mkdtemp(), "clone" )
    subprocess.run( [ "git", "clone", "-q", ROOT, clone ], check=True, capture_output=True )
    subprocess.run( [ "git", "config", "core.hooksPath", "tool/hooks" ], cwd=clone, check=True )
    return clone


@unittest.skipUnless( HAVE_LUPIN, "needs LUPIN_ROOT with src/scripts/install-git-hooks.sh" )
class InstallGitHooksTest( unittest.TestCase ):

    def setUp( self ):
        self.clone = clone_head()
        self.addCleanup( shutil.rmtree, os.path.dirname( self.clone ), True )
        proc = run( [ "tool/install-git-hooks.sh" ], self.clone )
        self.assertEqual( proc.returncode, 0, proc.stdout + proc.stderr )
        self.hooks = os.path.join( self.clone, ".git", "hooks" )

    def test_install_unsets_hookspath_and_links_both_chains( self ):
        self.assertNotEqual( run( [ "git", "config", "--get", "core.hooksPath" ], self.clone ).returncode, 0 )
        for name, script in ( ( "pre-commit", "pre-commit-chain.sh" ), ( "pre-push", "pre-push-chain.sh" ) ):
            path = os.path.join( self.hooks, name )
            self.assertTrue( os.path.islink( path ), name )
            self.assertEqual( os.path.realpath( path ), os.path.realpath( os.path.join( self.clone, "tool", "hooks", script ) ) )

    def test_second_install_is_a_no_op( self ):
        proc = run( [ "tool/install-git-hooks.sh" ], self.clone )
        self.assertEqual( proc.returncode, 0, proc.stdout + proc.stderr )
        self.assertIn( "pre-commit: already there", proc.stdout )

    def test_uninstall_removes_both_links( self ):
        proc = run( [ "tool/install-git-hooks.sh", "--uninstall" ], self.clone )
        self.assertEqual( proc.returncode, 0, proc.stdout + proc.stderr )
        self.assertFalse( os.path.lexists( os.path.join( self.hooks, "pre-commit" ) ) )
        self.assertFalse( os.path.lexists( os.path.join( self.hooks, "pre-push" ) ) )

    def test_both_gates_refuse_a_markdown_finding( self ):
        os.makedirs( os.path.join( self.clone, "src", "docs" ), exist_ok=True )
        with open( os.path.join( self.clone, "src", "docs", "probe.md" ), "w", encoding="utf-8" ) as f:
            f.write( "# Probe\n\nIt is VERY IMPORTANT that you READ THIS.\n" )
        run( [ "git", "add", "src/docs/probe.md" ], self.clone )
        head = run( [ "git", "rev-parse", "HEAD" ], self.clone ).stdout
        proc = run( [ "git", *IDENT, "commit", "-m", "probe" ], self.clone )
        out  = proc.stdout + proc.stderr
        self.assertNotEqual( proc.returncode, 0, out )
        self.assertIn( "[code-health pre-commit] REFUSED", out )   # Lupin's chain
        self.assertIn( "== markdown gate (staged pages)", out )     # the mobile gate ran too
        self.assertIn( "BLOCKED: markdown gate", out )
        self.assertEqual( run( [ "git", "rev-parse", "HEAD" ], self.clone ).stdout, head )

    def test_pre_push_runs_the_code_health_chain( self ):
        proc = subprocess.run( [ os.path.join( self.hooks, "pre-push" ), "origin", "x" ], cwd=self.clone,
                               input="", capture_output=True, text=True )
        self.assertEqual( proc.returncode, 0 )
        self.assertIn( "[code-health pre-push]", proc.stderr )

    @unittest.skipUnless( os.path.isfile( GUARD ), "needs PLANNING_IS_PROMPTING_ROOT with branch_guard.py" )
    def test_branch_guard_runs_once_hookspath_is_unset( self ):
        proc = run( [ "python3", GUARD, "install", "--repo", self.clone ], self.clone )
        self.assertEqual( proc.returncode, 0, proc.stdout + proc.stderr )
        env  = dict( os.environ, CLAUDECODE="1" )
        env.pop( "BRANCH_GUARD_ALLOW", None )
        proc = run( [ "git", "branch", "probe-guard" ], self.clone, env )
        self.assertNotEqual( proc.returncode, 0 )
        self.assertIn( "branch-guard: refusing to create probe-guard", proc.stderr )
        self.assertNotEqual( run( [ "git", "rev-parse", "--verify", "--quiet", "refs/heads/probe-guard" ], self.clone ).returncode, 0 )


class InstallRefusalTest( unittest.TestCase ):

    def test_install_refuses_in_a_linked_worktree_and_changes_nothing( self ):
        clone = clone_head()
        self.addCleanup( shutil.rmtree, os.path.dirname( clone ), True )
        tree  = os.path.join( os.path.dirname( clone ), "tree" )
        subprocess.run( [ "git", "worktree", "add", "-q", "--detach", tree ], cwd=clone, check=True, capture_output=True )
        proc = run( [ "tool/install-git-hooks.sh" ], tree, dict( os.environ, LUPIN_ROOT=LUPIN_ROOT or "/nonexistent" ) )
        self.assertEqual( proc.returncode, 2, proc.stdout + proc.stderr )
        self.assertIn( "linked worktree", proc.stderr )
        self.assertEqual( run( [ "git", "config", "--get", "core.hooksPath" ], clone ).stdout.strip(), "tool/hooks" )

    def test_pre_commit_chain_says_so_when_lupin_is_missing( self ):
        clone = clone_head()
        self.addCleanup( shutil.rmtree, os.path.dirname( clone ), True )
        env  = { k: v for k, v in os.environ.items() if k != "LUPIN_ROOT" }
        proc = run( [ "bash", "-c", "sed -n '/^lupin_chain=/,/^fi$/p' tool/hooks/pre-commit-chain.sh | bash" ], clone, env )
        self.assertEqual( proc.returncode, 0 )
        self.assertIn( "SKIPPED Lupin's code-health gate", proc.stderr )


if __name__ == "__main__":
    unittest.main()
