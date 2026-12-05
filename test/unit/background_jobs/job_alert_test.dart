// JobAlert reads the job a server job alert names. No job alert has been captured (the
// capture login receives none), so each text is built the way the arbiter's
// job_alert_watcher.alert_message builds it, from a captured summary entry.

import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/background_jobs/data/job_models.dart';
import 'package:lupin_mobile/features/background_jobs/domain/job_alert.dart';

import '../../_helpers/fixture_loader.dart';

// The server's format: "Background job {title}[ ({target})] is {STATE}: {first reason}".
String alertText( JobEntry e ) {
  final name   = e.target == null ? e.title : "${ e.title } (${ e.target })";
  final reason = e.reasons.isEmpty ? "no reason recorded" : e.reasons.first.text;
  return "Background job $name is ${ e.state.name.toUpperCase() }: $reason";
}

void main() {
  final summary = JobsSummary.fromJson( loadFixture( "background_jobs/jobs_summary.json" ) );
  final failing = summary.jobs.firstWhere( ( j ) => j.job == "test-promotion" );

  test( "an alert built from a captured failing job names that job and no other", () {
    final alert = JobAlert.parse( "alert", alertText( failing ) );
    expect( alert, isNotNull );
    expect( alert!.name, failing.title );
    expect( summary.jobs.where( alert.matches ).map( ( j ) => j.job ), [ "test-promotion" ] );
  } );

  test( "a target alert matches the target row, not the job's own row", () {
    final target = JobEntry.fromJson( {
      ...loadFixture( "background_jobs/jobs_summary.json" )[ "jobs" ][ 0 ] as Map<String, dynamic>,
      "target": "lupin-mobile",
    } )!;
    final alert = JobAlert.parse( "alert", alertText( target ) )!;
    expect( alert.name, "${ target.title } (lupin-mobile)" );
    expect( alert.matches( target ), isTrue );
    expect( alert.matches( summary.jobs[ 0 ] ), isFalse );
  } );

  test( "a title holding ' is ' still reads whole", () {
    expect( JobAlert.parse( "alert", "Background job Disk is full check is BEHIND: late" )!.name,
        "Disk is full check" );
  } );

  test( "anything else is not a job alert", () {
    expect( JobAlert.parse( "task", alertText( failing ) ), isNull );
    expect( JobAlert.parse( "alert", "[E2E-CARDGAP] simulated arbiter stall warning" ), isNull );
    expect( JobAlert.parse( "alert", "Background job Daily test promo…" ), isNull );   // cut before the state
  } );
}
