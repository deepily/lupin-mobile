#!/usr/bin/env python3
"""
Capture REAL `/api/jobs/summary` and `/api/cron-jobs` responses for the Background Jobs pane.

Why captured and not hand-written: the pane joins two server answers by job id, and both
carry many nullable figures. A fixture written by the hand that wrote the parser encodes
that hand's guesses about which fields are null. Only live data says which really are.

The capture also takes two Run now refusals that change nothing on the server:
  · an unknown job id, answered 404 `unknown_job` before any lock or launch
  · a registered job with no `run` command, answered 422 `not_runnable`, when one exists
It never asks for a run that could start, and it never flips a switch.

Redaction: a switch row's `last_changed_by` holds the address of whoever flipped it; it is
written as fixture@example.com, the placeholder the auth fixtures use.

Usage:
    export LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL=...
    export LUPIN_TEST_INTERACTIVE_MOCK_JOBS_PASSWORD=...
    export LUPIN_API_BASE_URL=http://localhost:7999        # optional
    python3 src/scripts/capture-jobs-fixtures.py

Writes to test/fixtures/background_jobs/:
    jobs_summary.json        GET /api/jobs/summary
    cron_jobs.json           GET /api/cron-jobs
    run_unknown_job.json     POST /api/jobs/<unknown>/run, status and body, for the operator
    run_not_operator.json    the same POST's 403, for any other login
    run_not_runnable.json    POST /api/jobs/<a job with no run command>/run, when one exists
    shape.json               the measured shape: states seen, jobs with targets, nulls
"""

from __future__ import annotations

import os
import sys
from pathlib import Path

sys.path.insert( 0, str( Path( __file__ ).resolve().parent ) )

import _fixture_lib as lib  # noqa: E402

DOMAIN           = "background_jobs"
DEFAULT_BASE_URL = "http://localhost:7999"
SUMMARY_PATH     = "/api/jobs/summary"
CRON_PATH        = "/api/cron-jobs"
UNKNOWN_JOB      = "fixture-no-such-job"
REDACTED_EMAIL   = "fixture@example.com"

# Figures the pane must show as "not reported" when null; the shape report counts them.
NULLABLE_FIELDS = (
    "last_attempt", "last_finished", "consecutive_failures", "work_found_last_run",
    "scan_debt", "fix_debt", "schedule", "liveness", "unknown_reason", "detail_link",
)


def redact_emails( cron: dict ) -> None:
    """
    Replace each switch row's `last_changed_by` address with the fixture placeholder.

    Ensures:
        - a value holding "@" becomes "fixture@example.com"; any other value is kept
        - the body is changed in place
    """
    for row in cron.get( "jobs" ) or []:
        who = row.get( "last_changed_by" )
        if isinstance( who, str ) and "@" in who: row[ "last_changed_by" ] = REDACTED_EMAIL


def _all_entries( jobs: list[ dict ] ) -> list[ dict ]:
    """Every job and every target, flattened."""
    out: list[ dict ] = []
    for job in jobs:
        out.append( job )
        out.extend( job.get( "targets" ) or [] )
    return out


def measure_shape( summary: dict, cron: dict ) -> dict:
    """
    Report what the live answers contain.

    Requires:
        - summary is the jobs-summary/1 body; cron is the cron-jobs body

    Ensures:
        - counts each state across jobs and targets, and names the jobs with targets
        - counts each nullable figure's nulls, so a test can rely on a null existing
        - names the switch rows the summary does not report on (cron-only rows)
    """
    jobs     = summary.get( "jobs" ) or []
    entries  = _all_entries( jobs )
    states: dict[ str, int ] = {}
    for e in entries:
        states[ e.get( "state", "?" ) ] = states.get( e.get( "state", "?" ), 0 ) + 1
    named = { j.get( "job" ) for j in jobs }
    return {
        "jobs"               : len( jobs ),
        "entries"            : len( entries ),
        "states"             : dict( sorted( states.items() ) ),
        "jobs_with_targets"  : sorted( j[ "job" ] for j in jobs if j.get( "targets" ) ),
        "runnable"           : sorted( j[ "job" ] for j in jobs if j.get( "runnable" ) ),
        "nulls"              : { f: sum( 1 for e in entries if e.get( f ) is None ) for f in NULLABLE_FIELDS },
        "cron_rows"          : len( cron.get( "jobs" ) or [] ),
        "cron_only"          : sorted( r[ "job" ] for r in cron.get( "jobs" ) or [] if r.get( "job" ) not in named ),
        "caller_is_operator" : summary.get( "caller_is_operator" ),
        "caller_is_admin"    : cron.get( "caller_is_admin" ),
    }


def main() -> int:
    email    = os.environ.get( "LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL" )
    password = os.environ.get( "LUPIN_TEST_INTERACTIVE_MOCK_JOBS_PASSWORD" )
    base_url = os.environ.get( "LUPIN_API_BASE_URL", DEFAULT_BASE_URL ).rstrip( "/" )
    if not email or not password:
        print( "ERROR: set LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL and "
               "LUPIN_TEST_INTERACTIVE_MOCK_JOBS_PASSWORD", file=sys.stderr )
        return 1

    print( f"Capturing background-jobs fixtures against {base_url}..." )
    _, access_token, _ = lib.login_for_capture( base_url, email, password )
    auth = { "Authorization": f"Bearer {access_token}" }

    code, summary = lib.get_json( base_url, SUMMARY_PATH, headers=auth )
    if code != 200:
        print( f"ERROR: {SUMMARY_PATH} answered {code}: {summary}", file=sys.stderr )
        return 1
    code, cron = lib.get_json( base_url, CRON_PATH, headers=auth )
    if code != 200:
        print( f"ERROR: {CRON_PATH} answered {code}: {cron}", file=sys.stderr )
        return 1
    redact_emails( cron )
    lib.write_fixture( DOMAIN, "jobs_summary.json", summary )
    lib.write_fixture( DOMAIN, "cron_jobs.json", cron )

    # A login that is not the operator is refused 403 before the registry is read, so the
    # unknown-job probe captures that refusal instead, and the not-runnable probe is skipped.
    code, body = lib.post_json( base_url, f"/api/jobs/{UNKNOWN_JOB}/run", {}, headers=auth )
    name = "run_not_operator.json" if code == 403 else "run_unknown_job.json"
    lib.write_fixture( DOMAIN, name, { "status_code": code, "body": body } )
    print( f"  run unknown job: HTTP {code}" )

    idle = next( ( j[ "job" ] for j in summary.get( "jobs" ) or [] if not j.get( "runnable" ) ), None )
    if code == 403:
        print( "  not the operator: no not_runnable capture" )
    elif idle is not None:
        code, body = lib.post_json( base_url, f"/api/jobs/{idle}/run", {}, headers=auth )
        if code == 422:
            lib.write_fixture( DOMAIN, "run_not_runnable.json", { "status_code": code, "body": body } )
        print( f"  run {idle} (not runnable): HTTP {code}" )
    else:
        print( "  every job is runnable: no not_runnable capture" )

    shape = measure_shape( summary, cron )
    lib.write_fixture( DOMAIN, "shape.json", shape )
    print( f"  jobs {shape[ 'jobs' ]}, entries {shape[ 'entries' ]}, states {shape[ 'states' ]}" )
    print( f"  with targets {shape[ 'jobs_with_targets' ]}, cron-only {shape[ 'cron_only' ]}" )
    if len( [ s for s, n in shape[ "states" ].items() if n ] ) < 2:
        print( "⚠️ fewer than two states captured; record it in the fixture README", file=sys.stderr )
    return 0


if __name__ == "__main__":
    raise SystemExit( main() )
