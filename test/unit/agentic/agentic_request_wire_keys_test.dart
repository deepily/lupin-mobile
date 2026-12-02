/// Pins the full wire shape of every agentic request.
///
/// Both `toSubmitArgs` and `toJson` are checked, with every field set and with none set.
///
/// `toJson` is built by spreading `toSubmitArgs` where the two share key names. Three
/// models keep separate maps because the endpoint renames keys: presentation (`source` vs
/// `source_path`), podcast and research-to-podcast (`research`/`languages` vs
/// `research_source`/`target_languages`). These cases pin both maps exactly, so neither
/// direction of drift goes unnoticed.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/agentic/data/bug_fix_expediter_models.dart';
import 'package:lupin_mobile/features/agentic/data/chained_models.dart';
import 'package:lupin_mobile/features/agentic/data/deep_research_models.dart';
import 'package:lupin_mobile/features/agentic/data/podcast_models.dart';
import 'package:lupin_mobile/features/agentic/data/presentation_models.dart';
import 'package:lupin_mobile/features/agentic/data/swe_team_models.dart';
import 'package:lupin_mobile/features/agentic/data/test_suite_models.dart';

/// One model's two maps, fully populated and empty.
typedef _Case = ( Map<String, dynamic> Function() full, Map<String, dynamic> Function() bare );

void main() {
  final submitArgs = <String, ( _Case, Map<String, dynamic>, Map<String, dynamic> )>{
    "SweTeamRequest" : (
      (
        () => const SweTeamRequest( task: "t", budget: 1.5, timeout: 60, leadModel: "lm",
            workerModel: "wm", websocketId: "ws", dryRun: true, scheduledAt: "at",
            monopolize: true ).toSubmitArgs(),
        () => const SweTeamRequest( task: "t" ).toSubmitArgs(),
      ),
      { "task": "t", "budget": 1.5, "timeout": 60, "lead_model": "lm", "worker_model": "wm",
        "dry_run": true },
      { "task": "t" },
    ),
    "DeepResearchRequest" : (
      (
        () => const DeepResearchRequest( query: "q", budget: 2.0, websocketId: "ws",
            leadModel: "lm", dryRun: true, audience: "a", audienceContext: "ac",
            scheduledAt: "at", monopolize: true ).toSubmitArgs(),
        () => const DeepResearchRequest( query: "q" ).toSubmitArgs(),
      ),
      { "query": "q", "budget": 2.0, "lead_model": "lm", "dry_run": true, "audience": "a",
        "audience_context": "ac" },
      { "query": "q" },
    ),
    "BugFixExpediterRequest" : (
      (
        () => const BugFixExpediterRequest( deadJobId: "d", extraContext: "x", dryRun: true,
            websocketId: "ws", scheduledAt: "at", monopolize: true ).toSubmitArgs(),
        () => const BugFixExpediterRequest( deadJobId: "d" ).toSubmitArgs(),
      ),
      { "dead_job_id": "d", "extra_context": "x", "dry_run": true },
      { "dead_job_id": "d" },
    ),
    "TestSuiteRequest" : (
      (
        () => const TestSuiteRequest( testTypes: "unit", pytestArgs: "-k x", dryRun: true,
            websocketId: "ws", scheduledAt: "at", autoFixOnFailure: false,
            envVars: { "A": "1" } ).toSubmitArgs(),
        () => const TestSuiteRequest().toSubmitArgs(),
      ),
      { "test_types": "unit", "pytest_args": "-k x", "dry_run": true,
        "auto_fix_on_failure": false, "env_vars": { "A": "1" } },
      { "test_types": "integration,e2e" },
    ),
    "PodcastGeneratorRequest" : (
      (
        () => const PodcastGeneratorRequest( researchSource: "r", targetLanguages: [ "es" ],
            maxSegments: 3, dryRun: true, scheduledAt: "at", monopolize: true ).toSubmitArgs(),
        () => const PodcastGeneratorRequest( researchSource: "r" ).toSubmitArgs(),
      ),
      { "research": "r", "languages": [ "es" ], "max_segments": 3, "dry_run": true },
      { "research": "r" },
    ),
    "PresentationGeneratorRequest" : (
      (
        () => const PresentationGeneratorRequest( sourcePath: "s", targetDurationMinutes: 10,
            audience: "a", theme: "th", contentModel: "cm", renderOnly: true, dryRun: true,
            scheduledAt: "at", monopolize: true ).toSubmitArgs(),
        () => const PresentationGeneratorRequest( sourcePath: "s" ).toSubmitArgs(),
      ),
      { "source": "s", "target_duration_minutes": 10, "audience": "a", "theme": "th",
        "content_model": "cm", "render_only": true, "dry_run": true },
      { "source": "s" },
    ),
    "ResearchToPodcastRequest" : (
      (
        () => const ResearchToPodcastRequest( query: "q", budget: 1.0, targetLanguages: [ "fr" ],
            maxSegments: 2, dryRun: true ).toSubmitArgs(),
        () => const ResearchToPodcastRequest( query: "q" ).toSubmitArgs(),
      ),
      { "query": "q", "budget": 1.0, "languages": [ "fr" ], "max_segments": 2, "dry_run": true },
      { "query": "q" },
    ),
  };

  final endpointJson = <String, ( _Case, Map<String, dynamic>, Map<String, dynamic> )>{
    "SweTeamRequest" : (
      (
        () => const SweTeamRequest( task: "t", budget: 1.5, timeout: 60, leadModel: "lm",
            workerModel: "wm", websocketId: "ws", dryRun: true, scheduledAt: "at",
            monopolize: true ).toJson(),
        () => const SweTeamRequest( task: "t" ).toJson(),
      ),
      { "task": "t", "budget": 1.5, "timeout": 60, "lead_model": "lm", "worker_model": "wm",
        "websocket_id": "ws", "dry_run": true, "scheduled_at": "at", "monopolize": true },
      { "task": "t" },
    ),
    "DeepResearchRequest" : (
      (
        () => const DeepResearchRequest( query: "q", budget: 2.0, websocketId: "ws",
            leadModel: "lm", dryRun: true, audience: "a", audienceContext: "ac",
            scheduledAt: "at", monopolize: true ).toJson(),
        () => const DeepResearchRequest( query: "q" ).toJson(),
      ),
      { "query": "q", "budget": 2.0, "websocket_id": "ws", "lead_model": "lm", "dry_run": true,
        "audience": "a", "audience_context": "ac", "scheduled_at": "at", "monopolize": true },
      { "query": "q" },
    ),
    "BugFixExpediterRequest" : (
      (
        () => const BugFixExpediterRequest( deadJobId: "d", extraContext: "x", dryRun: true,
            websocketId: "ws", scheduledAt: "at", monopolize: true ).toJson(),
        () => const BugFixExpediterRequest( deadJobId: "d" ).toJson(),
      ),
      { "dead_job_id": "d", "extra_context": "x", "dry_run": true, "websocket_id": "ws",
        "scheduled_at": "at", "monopolize": true },
      { "dead_job_id": "d" },
    ),
    "TestSuiteRequest" : (
      (
        () => const TestSuiteRequest( testTypes: "unit", pytestArgs: "-k x", dryRun: true,
            websocketId: "ws", scheduledAt: "at", autoFixOnFailure: false,
            envVars: { "A": "1" } ).toJson(),
        () => const TestSuiteRequest().toJson(),
      ),
      { "test_types": "unit", "pytest_args": "-k x", "dry_run": true, "websocket_id": "ws",
        "scheduled_at": "at", "auto_fix_on_failure": false, "env_vars": { "A": "1" } },
      { "test_types": "integration,e2e" },
    ),
    "PodcastGeneratorRequest" : (
      (
        () => const PodcastGeneratorRequest( researchSource: "r", targetLanguages: [ "es" ],
            maxSegments: 3, dryRun: true, scheduledAt: "at", monopolize: true ).toJson(),
        () => const PodcastGeneratorRequest( researchSource: "r" ).toJson(),
      ),
      { "research_source": "r", "target_languages": [ "es" ], "max_segments": 3,
        "dry_run": true, "scheduled_at": "at", "monopolize": true },
      { "research_source": "r" },
    ),
    "PresentationGeneratorRequest" : (
      (
        () => const PresentationGeneratorRequest( sourcePath: "s", targetDurationMinutes: 10,
            audience: "a", theme: "th", contentModel: "cm", renderOnly: true, dryRun: true,
            scheduledAt: "at", monopolize: true ).toJson(),
        () => const PresentationGeneratorRequest( sourcePath: "s" ).toJson(),
      ),
      { "source_path": "s", "target_duration_minutes": 10, "audience": "a", "theme": "th",
        "content_model": "cm", "render_only": true, "dry_run": true, "scheduled_at": "at",
        "monopolize": true },
      { "source_path": "s" },
    ),
    "ResearchToPodcastRequest" : (
      (
        () => const ResearchToPodcastRequest( query: "q", budget: 1.0, targetLanguages: [ "fr" ],
            maxSegments: 2, dryRun: true ).toJson(),
        () => const ResearchToPodcastRequest( query: "q" ).toJson(),
      ),
      { "query": "q", "budget": 1.0, "target_languages": [ "fr" ], "max_segments": 2,
        "dry_run": true },
      { "query": "q" },
    ),
  };

  for ( final ( label, table ) in [ ( "toSubmitArgs", submitArgs ), ( "toJson", endpointJson ) ] ) {
    group( "$label wire keys", () {
      for ( final entry in table.entries ) {
        final ( ( full, bare ), wantFull, wantBare ) = entry.value;

        test( "${ entry.key } with every field set", () {
          expect( full(), equals( wantFull ) );
        } );

        test( "${ entry.key } with only the required fields", () {
          expect( bare(), equals( wantBare ) );
        } );
      }
    } );
  }

  test( "ResearchToPresentationRequest.toJson is exactly its submit args", () {
    const r = ResearchToPresentationRequest( query: "q", budget: 1.0, targetDurationMinutes: 5,
        theme: "th", audience: "a", audienceContext: "ac", leadModel: "lm", dryRun: true );
    final want = { "query": "q", "budget": 1.0, "target_duration_minutes": 5, "theme": "th",
        "audience": "a", "audience_context": "ac", "lead_model": "lm", "dry_run": true };

    expect( r.toSubmitArgs(), equals( want ) );
    expect( r.toJson(), equals( want ) );
  } );
}
