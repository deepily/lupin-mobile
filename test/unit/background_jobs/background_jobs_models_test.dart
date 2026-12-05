// Models, the join and the text rules of the Background Jobs pane, over the captured
// fixtures in test/fixtures/background_jobs/ (src/scripts/capture-jobs-fixtures.py).

import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/background_jobs/data/cron_job_models.dart';
import 'package:lupin_mobile/features/background_jobs/data/job_models.dart';
import 'package:lupin_mobile/features/background_jobs/domain/job_format.dart';

import '../../_helpers/fixture_loader.dart';

const String kToday = "2026-12-05T12:01:12-05:00";

JobEntry entry( Map<String, Object?> overrides ) {
  final base = <String, Object?>{ "job": "j", "title": "J", "state": "healthy", ...overrides };
  return JobEntry.fromJson( base )!;
}

void main() {
  final summaryJson = loadFixture( "background_jobs/jobs_summary.json" );
  final cronJson    = loadFixture( "background_jobs/cron_jobs.json" );
  final summary     = JobsSummary.fromJson( summaryJson );
  final cron        = CronJobList.fromJson( cronJson );

  group( "parsing the captured summary", () {
    test( "every captured job parses, with the server's flags", () {
      expect( summary.jobs.length, ( summaryJson[ "jobs" ] as List ).length );
      expect( summary.callerIsOperator, summaryJson[ "caller_is_operator" ] );
      expect( summary.generatedAt, summaryJson[ "generated_at" ] );
      expect( summary.reportingOff, summaryJson[ "reporting_off" ] );
    } );

    test( "the failing job keeps its attempt, reasons, strip and schedule", () {
      final job = summary.jobs.firstWhere( ( j ) => j.job == "test-promotion" );
      expect( job.state, JobState.failing );
      expect( job.lastAttempt!.outcome, "failed" );
      expect( job.lastAttempt!.failure, "gcloud-login-expired" );
      expect( job.reasons.map( ( r ) => r.state ), [ JobState.failing, JobState.behind ] );
      expect( job.strip, isNotEmpty );
      expect( job.schedule!.entries, contains( "cron 0 19 * * *" ) );
      expect( job.runnable, isTrue );
    } );

    test( "null figures stay null, never zero", () {
      final nulls = loadFixture( "background_jobs/shape.json" )[ "nulls" ] as Map;
      expect( summary.jobs.where( ( j ) => j.lastAttempt == null ).length, nulls[ "last_attempt" ] );
      expect( summary.jobs.where( ( j ) => j.lastFinishedAt == null ).length, nulls[ "last_finished" ] );
      expect( summary.jobs.where( ( j ) => j.scanDebt == null ).length, nulls[ "scan_debt" ] );
      expect( summary.jobs.where( ( j ) => j.fixDebt == null ).length, nulls[ "fix_debt" ] );
      expect( summary.jobs.where( ( j ) => j.workFoundLastRun == null ).length, nulls[ "work_found_last_run" ] );
    } );

    test( "a liveness job carries its unit and up flag", () {
      final job = summary.jobs.firstWhere( ( j ) => j.liveness != null );
      expect( job.liveness!.unit, isNotEmpty );
      expect( lastRunText( job, kToday ), anyOf( startsWith( "up (" ), startsWith( "down (" ), contains( "not loaded" ) ) );
    } );

    test( "an unknown state word and a non-map read safely", () {
      expect( JobState.parse( "exploded" ), JobState.unknown );
      expect( JobEntry.fromJson( "nope" ), isNull );
      expect( JobEntry.fromJson( { "title": "no id" } ), isNull );
      expect( JobsSummary.fromJson( null ).jobs, isEmpty );
    } );
  } );

  group( "the join", () {
    test( "summary and switches: one entry per summary job, then the cron-only rows", () {
      final merged    = mergeJobs( summary.jobs, cron.jobs );
      final cronOnly  = ( loadFixture( "background_jobs/shape.json" )[ "cron_only" ] as List ).cast<String>();
      expect( merged.length, summary.jobs.length + cronOnly.length );
      expect( merged.take( summary.jobs.length ).map( ( j ) => j.job ), summary.jobs.map( ( j ) => j.job ) );
      final named     = { for ( final j in summary.jobs ) j.job };
      expect( merged.skip( summary.jobs.length ).map( ( j ) => j.job ),
          [ for ( final r in cron.jobs ) if ( !named.contains( r.job ) ) r.job ] );
      expect( merged.skip( summary.jobs.length ).map( ( j ) => j.job ).toSet(), cronOnly.toSet() );
      expect( merged.skip( summary.jobs.length ).every( ( j ) => j.cronOnly && j.state == JobState.unknown ), isTrue );
      final dup = merged.firstWhere( ( j ) => j.job == "duplicate-check-lupin" );
      expect( dup.cron!.job, "duplicate-check-lupin" );
    } );

    test( "summary only: every job without a switch", () {
      final merged = mergeJobs( summary.jobs, const [] );
      expect( merged.length, summary.jobs.length );
      expect( merged.every( ( j ) => j.cron == null && !j.cronOnly ), isTrue );
    } );

    test( "switches only: every row becomes a cron-only entry", () {
      final merged = mergeJobs( const [], cron.jobs );
      expect( merged.length, cron.jobs.length );
      expect( merged.every( ( j ) => j.cronOnly ), isTrue );
      expect( badgeText( merged.first ), "NOT REPORTING" );
      expect( lastRunText( merged.first, kToday ), merged.first.cron!.schedule );
    } );

    test( "neither: an empty list", () {
      expect( mergeJobs( const [], const [] ), isEmpty );
    } );

    test( "a target keeps no switch even when its job has one", () {
      final parent = entry( {
        "job": "dup", "targets": [ { "job": "dup", "target": "lupin-mobile", "title": "Dup", "state": "behind" } ],
      } );
      final merged = mergeJobs( [ parent ], const [ CronJob( job: "dup", title: "Dup", enabled: true ) ] );
      expect( merged.single.cron, isNotNull );
      expect( merged.single.targets.single.cron, isNull );
      expect( merged.single.targets.single.key, "dup/lupin-mobile" );
    } );

    test( "a switch change swaps the row in the jobs and in the list", () {
      final snapshot = BackgroundJobsSnapshot(
        jobs     : mergeJobs( summary.jobs, cron.jobs ),
        cronRows : cron.jobs,
      );
      const flipped = CronJob( job: "duplicate-check-lupin", title: "Duplicate check (Lupin)", enabled: false );
      final next    = snapshot.withCronRows( [ flipped ] );
      expect( next.jobs.firstWhere( ( j ) => j.job == flipped.job ).cron!.enabled, isFalse );
      expect( next.cronRows.firstWhere( ( r ) => r.job == flipped.job ).enabled, isFalse );
      expect( snapshot.withCronRows( const [] ), same( snapshot ) );
    } );
  } );

  group( "text rules, matching the desktop pane's words", () {
    test( "formatWhen: today is HH:MM, another day MM-DD HH:MM, null is not reported", () {
      expect( formatWhen( "2026-12-05T11:22:42-05:00", kToday ), "11:22" );
      expect( formatWhen( "2026-12-04T19:04:49-05:00", kToday ), "12-04 19:04" );
      expect( formatWhen( null, kToday ), kNotReported );
      expect( formatWhen( "soon", kToday ), "soon" );
    } );

    test( "counts get thousands commas; arrows compare the ends", () {
      expect( formatCount( 2982 ), "2,982" );
      expect( formatCount( null ), kNotReported );
      expect( trendArrow( const [ JobPoint( at: "a", value: 1 ), JobPoint( at: "b", value: 4 ) ] ), "▲" );
      expect( trendArrow( const [ JobPoint( at: "a", value: 4 ), JobPoint( at: "b", value: 1 ) ] ), "▼" );
      expect( trendArrow( const [ JobPoint( at: "a", value: 4 ), JobPoint( at: "b", value: 4 ) ] ), "=" );
      expect( trendArrow( const [ JobPoint( at: "a", value: 4 ) ] ), "" );
    } );

    test( "last run: failed, login refused, skipped, found nothing, silent, never reported", () {
      String run( Map<String, Object?> attempt, { Object? found } ) =>
          lastRunText( entry( { "last_attempt": attempt, "work_found_last_run": found } ), kToday );
      const at = "2026-11-06T19:31:00-05:00";
      expect( run( { "started_at": at, "outcome": "failed", "failure": "stale_branch" } ), "11-06 19:31 failed (stale_branch)" );
      expect( run( { "started_at": at, "outcome": "failed" } ), "11-06 19:31 failed" );
      expect( run( { "started_at": at, "outcome": "auth_failed", "failure": "401" } ), "11-06 19:31 login refused (401), log in again" );
      expect( run( { "started_at": at, "outcome": "auth_failed" } ), "11-06 19:31 login refused, log in again" );
      expect( run( { "started_at": at, "outcome": "skipped" } ), "11-06 19:31 skipped" );
      expect( run( { "started_at": at, "outcome": "clean" }, found: 0 ), "ran 11-06 19:31, found nothing" );
      expect( run( { "started_at": at, "outcome": "carried" }, found: 3 ), "11-06 19:31 carried" );
      expect( lastRunText( entry( { "state": "silent", "schedule": { "last_due": "2026-12-05T10:00:00-05:00" } } ), kToday ),
          "SILENT, due 10:00, nothing since" );
      expect( lastRunText( entry( { "state": "unknown" } ), kToday ), "never reported" );
      expect( lastRunText( entry( {} ), kToday ), "no run recorded" );
      expect( lastRunText( entry( { "liveness": { "unit": "u", "up": null } } ), kToday ), "unit u is not loaded" );
      expect( lastRunText( entry( { "liveness": { "unit": "u", "up": false } } ), kToday ), "down (u)" );
    } );

    test( "badge: first state, then each other reason state, then schedule flags", () {
      final job = summary.jobs.firstWhere( ( j ) => j.job == "test-promotion" );
      expect( badgeText( job ), "FAILING · BEHIND" );
      expect( badgeText( entry( { "unscheduled": true, "schedule_unverified": true } ) ),
          "healthy · UNSCHEDULED · schedule unverified" );
    } );

    test( "header: reported jobs only, empty states left out", () {
      final merged = mergeJobs( summary.jobs, cron.jobs );
      expect( headerLine( merged ), "${ summary.jobs.length } jobs: 19 healthy, 2 behind, 1 failing" );
      expect( headerLine( const [] ), "0 jobs" );
      expect( headerLine( [ entry( {} ) ] ), "1 job: 1 healthy" );
    } );

    test( "figures: scan, fix and clears only where they apply", () {
      expect( figuresLine( entry( {} ) ), "" );
      expect( scanText( entry( { "applies": { "scan_debt": true } } ) ), kNotReported );
      expect( fixText( entry( { "applies": { "fix_debt": true } } ) ), "rows: $kNotReported" );
      final debt = entry( {
        "applies"  : { "scan_debt": true, "fix_debt": true },
        "scan_debt": { "count": 1200, "points": [ { "at": "a", "value": 1500 }, { "at": "b", "value": 1200 } ],
                       "clears_in": { "kind": "days", "days": 3 } },
        "fix_debt" : { "kind": "rows", "unfiled": 2, "points": [] },
      } );
      expect( figuresLine( debt ), "Scan: 1,200 ▼ · Fix: unfiled 2 · Clears: 3 days" );
      expect( scanText( entry( { "applies": { "scan_debt": true },
          "scan_debt": { "freshness": { "age_hours": 2.4, "stale_after_hours": 36 } } } ) ), "age 2 h of 36" );
      expect( fixText( entry( { "applies": { "fix_debt": true }, "fix_debt": { "kind": "reported", "open_reported": 4 } } ) ),
          "named 4, not acted on" );
      expect( clearsText( entry( { "applies": { "scan_debt": true }, "scan_debt": { "clears_in": { "kind": "never_at_this_rate" } } } ) ),
          "never at this rate" );
      expect( clearsText( entry( { "applies": { "scan_debt": true }, "scan_debt": { "clears_in": { "kind": "days", "days": 1 } } } ) ),
          "1 day" );
    } );

    test( "clears in: the server's decimal days print as the desktop prints them", () {
      String clears( String job ) => clearsText( summary.jobs.firstWhere( ( j ) => j.job == job ) );
      expect( clears( "wiki-librarian-lupin-mobile" ), "1.7 days" );
      expect( clears( "duplicate-check-lupin" ), "0 days" );
    } );

    test( "not reported names every null figure that applies, and skips what does not", () {
      expect( notReportedNames( entry( {} ) ), [ "last finished run" ] );
      expect( notReportedNames( entry( { "applies": { "scan_debt": true, "fix_debt": true } } ) ),
          [ "last finished run", "scan debt", "fix debt" ] );
      expect( notReportedNames( entry( { "applies": { "fix_debt": true }, "fix_debt": { "kind": "rows" },
          "last_finished": { "started_at": "x", "outcome": "clean" } } ) ),
          [ "unfiled rows", "open rows", "rows closed in window" ] );
    } );

    test( "grace and alert interval in words", () {
      expect( graceText( entry( { "schedule": { "grace_minutes": 30 } } ) ), "30 minutes" );
      expect( graceText( entry( { "schedule": { "grace_minutes": 30, "grace_seconds": 90 } } ) ), "90 seconds" );
      expect( graceText( entry( {} ) ), kNotReported );
      expect( notifyIntervalText( entry( { "notify_interval_seconds": 3600 } ) ), "every 1 h" );
      expect( notifyIntervalText( entry( { "notify_interval_seconds": 600 } ) ), "every 10 min" );
      expect( notifyIntervalText( entry( { "notify_interval_seconds": 45 } ) ), "every 45 s" );
    } );

    test( "switch texts: state, reads, changed, inside", () {
      expect( switchStateText( null ), "UNKNOWN" );
      expect( switchReadsText( const CronJob( job: "a", title: "A", reads: "tick" ) ), "reads its switch every tick" );
      expect( switchReadsText( const CronJob( job: "a", title: "A" ) ), "does not read its switch yet" );
      expect( switchChangedText( const CronJob( job: "a", title: "A", lastChangedBy: "rick",
          lastChangedAt: "2026-12-01T09:30:12-05:00" ) ), "rick, 2026-12-01 09:30" );
      const host  = CronJob( job: "h", title: "H", enabled: false );
      const child = CronJob( job: "c", title: "C", inside: "h" );
      expect( switchInsideText( child, const [ host, child ] ), "off while h is off" );
      expect( switchInsideText( host, const [ host, child ] ), isNull );
    } );
  } );

  group( "sorting", () {
    final a = entry( { "job": "a", "title": "Alpha", "state": "failing",
        "last_attempt": { "started_at": "2026-12-05T10:00:00-05:00", "outcome": "failed" } } );
    final b = entry( { "job": "b", "title": "Bravo", "state": "healthy",
        "last_attempt": { "started_at": "2026-12-05T11:00:00-05:00", "outcome": "clean" } } );
    final c = entry( { "job": "c", "title": "Charlie", "state": "behind" } );
    List<String> ids( List<JobEntry> l ) => [ for ( final j in l ) j.job ];

    test( "default is title A to Z, then target", () {
      final lower = entry( { "job": "l", "title": "beta" } );
      expect( ids( sortJobs( [ c, lower, a ] ) ), [ "a", "l", "c" ] );
      final t1 = entry( { "job": "a", "title": "Alpha", "target": "z" } );
      final t2 = entry( { "job": "a", "title": "Alpha", "target": "m" } );
      expect( ids( sortJobs( [ c, b, a ] ) ), [ "a", "b", "c" ] );
      expect( sortJobs( [ t1, t2 ] ).map( ( j ) => j.target ), [ "m", "z" ] );
    } );

    test( "service, status and last run, each both ways", () {
      expect( ids( sortJobs( [ c, b, a ], const JobSort( key: JobSortKey.service, ascending: false ) ) ), [ "c", "b", "a" ] );
      expect( ids( sortJobs( [ c, b, a ], const JobSort( key: JobSortKey.status ) ) ), [ "b", "c", "a" ] );
      expect( ids( sortJobs( [ c, b, a ], const JobSort( key: JobSortKey.status, ascending: false ) ) ), [ "a", "c", "b" ] );
      expect( ids( sortJobs( [ b, a, c ], const JobSort( key: JobSortKey.lastRun ) ) ), [ "c", "a", "b" ] );
      expect( ids( sortJobs( [ b, a, c ], const JobSort( key: JobSortKey.lastRun, ascending: false ) ) ), [ "b", "a", "c" ] );
    } );

    test( "the input list is kept", () {
      final input = [ c, b, a ];
      sortJobs( input );
      expect( ids( input ), [ "c", "b", "a" ] );
      expect( const JobSort( key: JobSortKey.status ), const JobSort( key: JobSortKey.status ) );
      expect( const JobSort().hashCode, JobSort.byDefault.hashCode );
    } );
  } );
}
