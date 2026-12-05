import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/agentic/data/agentic_common_models.dart';
import 'package:lupin_mobile/features/agentic/data/bug_fix_expediter_models.dart';
import 'package:lupin_mobile/features/agentic/data/chained_models.dart';
import 'package:lupin_mobile/features/agentic/data/deep_research_models.dart';
import 'package:lupin_mobile/features/agentic/data/podcast_models.dart';
import 'package:lupin_mobile/features/agentic/data/presentation_models.dart';
import 'package:lupin_mobile/features/agentic/data/swe_team_models.dart';
import 'package:lupin_mobile/features/agentic/data/test_fix_expediter_models.dart';
import 'package:lupin_mobile/features/agentic/data/test_suite_models.dart';
import 'package:lupin_mobile/features/queue/data/queue_models.dart';

void main() {
  // ─────────────────────────────────────────────
  // AgenticSubmitResponse
  // ─────────────────────────────────────────────
  group( 'AgenticSubmitResponse', () {
    test( 'fromJson parses required fields', () {
      final r = AgenticSubmitResponse.fromJson( {
        'status'        : 'queued',
        'job_id'        : 'dr-abc123',
        'queue_position': 2,
      } );
      expect( r.status,        'queued'   );
      expect( r.jobId,         'dr-abc123' );
      expect( r.queuePosition, 2          );
      expect( r.message,       isNull     );
    } );

    test( 'fromJson defaults queuePosition to 0 when absent', () {
      final r = AgenticSubmitResponse.fromJson( {
        'status': 'queued',
        'job_id': 'pg-xyz',
      } );
      expect( r.queuePosition, 0      );
      expect( r.message,       isNull );
    } );
  } );

  // ─────────────────────────────────────────────
  // TfeResumeResponse
  // ─────────────────────────────────────────────
  group( 'TfeResumeResponse', () {
    test( 'fromJson parses all fields', () {
      final r = ResumeCheckpointResponse.fromJson( {
        'status'          : 'queued',
        'resumed_job_id'  : 'tfe-001',
        'original_job_id' : 'tfe-000',
        'resume_from_phase': 3,
        'phase_name'      : 'fix_apply',
        'resume_count'    : 1,
      } );
      expect( r.status,           'queued'    );
      expect( r.resumedJobId,     'tfe-001'   );
      expect( r.originalJobId,    'tfe-000'   );
      expect( r.resumeFromPhase,  3           );
      expect( r.phaseName,        'fix_apply' );
      expect( r.resumeCount,      1           );
    } );

    test( 'a missing status takes the word the resume-from call supplies', () {
      final r = ResumeCheckpointResponse.fromJson(
        { 'resumed_job_id': 'a', 'original_job_id': 'b' },
        statusIfMissing: 'resumed',
      );
      expect( r.status, 'resumed' );
    } );

    test( 'a missing status is an error for the checkpoint resume', () {
      expect(
        () => ResumeCheckpointResponse.fromJson( { 'resumed_job_id': 'a', 'original_job_id': 'b' } ),
        throwsA( isA<TypeError>() ),
      );
    } );
  } );

  // ─────────────────────────────────────────────
  // DeepResearchRequest
  // ─────────────────────────────────────────────
  group( 'DeepResearchRequest', () {
    test( 'toSubmitArgs includes required query only when optionals absent', () {
      final j = const DeepResearchRequest( query: 'AI trends' ).toSubmitArgs();
      expect( j[ 'query'    ], 'AI trends' );
      expect( j.containsKey( 'budget'   ), isFalse );
      expect( j.containsKey( 'dry_run'  ), isFalse );
    } );

    test( 'toSubmitArgs includes optionals when set', () {
      final j = const DeepResearchRequest(
        query   : 'test',
        budget  : 5.0,
        dryRun  : true,
        audience: 'expert',
      ).toSubmitArgs();
      expect( j[ 'budget'   ], 5.0     );
      expect( j[ 'dry_run'  ], true    );
      expect( j[ 'audience' ], 'expert' );
    } );
  } );

  // ─────────────────────────────────────────────
  // DeepResearchReport
  // ─────────────────────────────────────────────
  group( 'DeepResearchReport', () {
    test( 'fromJson reads markdownText from report key', () {
      final r = DeepResearchReport.fromJson( {
        'job_id': 'dr-1',
        'report': '# Title\ncontent',
      } );
      expect( r.markdownText, '# Title\ncontent' );
    } );

    test( 'fromJson falls back to content key', () {
      final r = DeepResearchReport.fromJson( {
        'job_id' : 'dr-2',
        'content': 'fallback text',
      } );
      expect( r.markdownText, 'fallback text' );
    } );
  } );

  // ─────────────────────────────────────────────
  // PodcastGeneratorRequest
  // ─────────────────────────────────────────────
  group( 'PodcastGeneratorRequest', () {
    test( 'toSubmitArgs serialises researchSource as research', () {
      final j = const PodcastGeneratorRequest( researchSource: '/reports/dr-1.md' ).toSubmitArgs();
      expect( j[ 'research' ], '/reports/dr-1.md' );
      expect( j.containsKey( 'languages' ), isFalse );
    } );

    test( 'toSubmitArgs includes languages when non-empty', () {
      final j = const PodcastGeneratorRequest(
        researchSource : 'src',
        targetLanguages: [ 'en', 'es' ],
      ).toSubmitArgs();
      expect( j[ 'languages' ], [ 'en', 'es' ] );
    } );
  } );

  // ─────────────────────────────────────────────
  // PresentationGeneratorRequest
  // ─────────────────────────────────────────────
  group( 'PresentationGeneratorRequest', () {
    test( 'toSubmitArgs serialises sourcePath as source', () {
      final j = const PresentationGeneratorRequest( sourcePath: '/reports/dr-1.md' ).toSubmitArgs();
      expect( j[ 'source' ], '/reports/dr-1.md' );
      expect( j.containsKey( 'theme'       ), isFalse );
      expect( j.containsKey( 'render_only' ), isFalse );
    } );

    test( 'toSubmitArgs includes render_only when true', () {
      final j = const PresentationGeneratorRequest(
        sourcePath : 'src',
        renderOnly : true,
        theme      : 'dark',
      ).toSubmitArgs();
      expect( j[ 'render_only' ], true   );
      expect( j[ 'theme'       ], 'dark' );
    } );
  } );

  // ─────────────────────────────────────────────
  // SweTeamRequest
  // ─────────────────────────────────────────────
  group( 'SweTeamRequest', () {
    test( 'toSubmitArgs serialises task', () {
      final j = const SweTeamRequest( task: 'fix the bug' ).toSubmitArgs();
      expect( j[ 'task' ], 'fix the bug' );
    } );

    // Row f53ee491: the server retired the trust system in v0.2.5, trust_mode argument included.
    test( 'the submit args do not carry trust_mode', () {
      const r = SweTeamRequest( task: 't', budget: 5, leadModel: 'm' );
      expect( r.toSubmitArgs().containsKey( 'trust_mode' ), isFalse );
    } );
  } );

  // ─────────────────────────────────────────────
  // BugFixExpediterRequest
  // ─────────────────────────────────────────────
  group( 'BugFixExpediterRequest', () {
    test( 'toSubmitArgs serialises deadJobId', () {
      final j = const BugFixExpediterRequest( deadJobId: 'bfe-xyz' ).toSubmitArgs();
      expect( j[ 'dead_job_id' ], 'bfe-xyz' );
      expect( j.containsKey( 'extra_context' ), isFalse );
    } );

    test( 'toSubmitArgs includes extra_context when set', () {
      final j = const BugFixExpediterRequest(
        deadJobId   : 'bfe-1',
        extraContext: 'timeout in phase 3',
      ).toSubmitArgs();
      expect( j[ 'extra_context' ], 'timeout in phase 3' );
    } );
  } );

  // ─────────────────────────────────────────────
  // TestSuiteRequest
  // ─────────────────────────────────────────────
  group( 'TestSuiteRequest', () {
    test( 'toSubmitArgs includes default test_types', () {
      final j = const TestSuiteRequest().toSubmitArgs();
      expect( j[ 'test_types' ], 'integration,e2e' );
      expect( j.containsKey( 'dry_run' ), isFalse );
    } );

    test( 'toSubmitArgs includes testTypes and autoFixOnFailure when set', () {
      final j = const TestSuiteRequest(
        testTypes      : 'unit,integration',
        autoFixOnFailure: true,
        dryRun         : true,
      ).toSubmitArgs();
      expect( j[ 'test_types'         ], 'unit,integration' );
      expect( j[ 'auto_fix_on_failure' ], true              );
      expect( j[ 'dry_run'            ], true               );
    } );
  } );

  // ─────────────────────────────────────────────
  // TfeResumeFromRequest
  // ─────────────────────────────────────────────
  group( 'TfeResumeFromRequest', () {
    test( 'toJson serialises resume_from', () {
      final j = const TfeResumeFromRequest( resumeFrom: 'tfe-abc' ).toJson();
      expect( j[ 'resume_from' ], 'tfe-abc' );
    } );
  } );

  // ─────────────────────────────────────────────
  // ResearchToPodcastRequest
  // ─────────────────────────────────────────────
  group( 'ResearchToPodcastRequest', () {
    test( 'toSubmitArgs serialises query', () {
      final j = const ResearchToPodcastRequest( query: 'quantum computing' ).toSubmitArgs();
      expect( j[ 'query' ], 'quantum computing' );
      expect( j.containsKey( 'budget' ), isFalse );
    } );
  } );

  // ─────────────────────────────────────────────
  // ResearchToPresentationRequest
  // ─────────────────────────────────────────────
  group( 'ResearchToPresentationRequest', () {
    test( 'toSubmitArgs serialises query and theme', () {
      final j = const ResearchToPresentationRequest(
        query : 'machine learning',
        theme : 'minimal',
        dryRun: true,
      ).toSubmitArgs();
      expect( j[ 'query'   ], 'machine learning' );
      expect( j[ 'theme'   ], 'minimal'          );
      expect( j[ 'dry_run' ], true               );
    } );
  } );
}
