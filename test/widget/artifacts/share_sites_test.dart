/// The four share sites and their failure snackbars.
///
/// Each hands the right file to the share sheet, and each shows a red snackbar when sharing fails.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lupin_mobile/core/testing/test_keys.dart';
import 'package:lupin_mobile/features/artifacts/markdown_report_viewer.dart';
import 'package:lupin_mobile/features/artifacts/slide_deck_viewer.dart';
import 'package:lupin_mobile/features/docs/data/doc_link.dart';
import 'package:lupin_mobile/features/docs/data/doc_models.dart';
import 'package:lupin_mobile/features/docs/data/doc_repository.dart';
import 'package:lupin_mobile/features/docs/presentation/doc_viewer_screen.dart';
import 'package:lupin_mobile/services/artifacts/io_file_service.dart';

import '../../helpers/fake_share_sheet.dart';

class _MockIo   extends Mock implements IoFileService {}
class _MockDocs extends Mock implements DocRepository {}

void main() {
  late FakeShareSheet sheet;

  setUp( () => sheet = FakeShareSheet()..install() );
  tearDown( () async {
    sheet.uninstall();
    await GetIt.instance.reset();
  } );

  /// Taps [target] and waits, in real time because the site writes a file, until [done] holds.
  Future<void> tapAndWait( WidgetTester tester, Finder target, bool Function() done ) async {
    await tester.runAsync( () async {
      await tester.tap( target );
      for ( var i = 0; i < 200 && !done(); i++ ) {
        await Future<void>.delayed( const Duration( milliseconds: 5 ) );
        await tester.pump();
      }
    } );
    await tester.pump();
  }

  bool snackShown() => find.byType( SnackBar ).evaluate().isNotEmpty;

  void expectRedSnack( WidgetTester tester, String start ) {
    final bar = tester.widget<SnackBar>( find.byType( SnackBar ) );
    expect( bar.backgroundColor, Colors.red );
    expect( ( bar.content as Text ).data, allOf( startsWith( start ), contains( 'no share target' ) ) );
  }

  String sharedText() => File( sheet.shared.single.single ).readAsStringSync();

  group( 'markdown report viewer', () {
    Future<void> pump( WidgetTester tester ) => tester.pumpWidget( const MaterialApp(
      home: MarkdownReportViewer( jobId: 'job-1', markdownText: '# Findings' ),
    ) );

    testWidgets( 'shares the report as <job>-report.md', ( tester ) async {
      await pump( tester );
      await tapAndWait( tester, find.byTooltip( 'Share' ), () => sheet.shared.isNotEmpty );

      expect( sheet.shared.single.single, endsWith( '/job-1-report.md' ) );
      expect( sharedText(), '# Findings' );
      expect( find.byType( SnackBar ), findsNothing );
    } );

    testWidgets( 'a failed share shows a red snackbar', ( tester ) async {
      sheet.failWith = 'no share target';
      await pump( tester );
      await tapAndWait( tester, find.byTooltip( 'Share' ), snackShown );

      expectRedSnack( tester, 'Share failed: ' );
    } );
  } );

  testWidgets( 'slide deck viewer: a failed share shows a red snackbar', ( tester ) async {
    final io = _MockIo();
    when( () => io.downloadToCache( any(), any() ) ).thenThrow( const IoFileException( 'no share target' ) );
    GetIt.instance.registerSingleton<IoFileService>( io );

    await tester.pumpWidget( const MaterialApp(
      home: SlideDeckViewer( jobId: 'job-2', deckPath: 'decks/job-2.pptx' ),
    ) );
    await tapAndWait( tester, find.byTooltip( 'Share' ), snackShown );

    expectRedSnack( tester, 'Share failed: ' );
  } );

  group( 'document viewer', () {
    const source = '# Plan';

    Future<void> pump( WidgetTester tester ) async {
      final link = classifyDocHref( '/app/docs?path=lupin-mobile/src/rnd/my%20plan.md', label: 'Open: plan' );
      final docs = _MockDocs();
      when( () => docs.fetch( link ) ).thenAnswer( ( _ ) async => DocContent(
        kind      : DocContentKind.markdown,
        mediaType : 'text/markdown',
        text      : source,
        bytes     : utf8.encode( source ),
      ) );
      await tester.pumpWidget( MaterialApp( home: DocViewerScreen( link: link, repository: docs ) ) );
      await tester.pumpAndSettle();
    }

    final download = find.byKey( const Key( TestKeys.docViewerDownloadButton ) );
    final share    = find.byKey( const Key( TestKeys.docViewerShareButton ) );

    testWidgets( 'download shares the original bytes under a safe file name', ( tester ) async {
      await pump( tester );
      await tapAndWait( tester, download, () => sheet.shared.isNotEmpty );

      expect( sheet.shared.single.single, endsWith( '/my-plan.md' ) );
      expect( sharedText(), source );
    } );

    testWidgets( 'a failed download shows a red snackbar', ( tester ) async {
      sheet.failWith = 'no share target';
      await pump( tester );
      await tapAndWait( tester, download, snackShown );

      expectRedSnack( tester, 'Download failed: ' );
    } );

    testWidgets( 'share sends the text under the document name', ( tester ) async {
      await pump( tester );
      await tapAndWait( tester, share, () => sheet.shared.isNotEmpty );

      expect( sheet.shared.single.single, endsWith( '/my plan.md' ) );
      expect( sharedText(), source );
    } );

    testWidgets( 'a failed share shows a red snackbar', ( tester ) async {
      sheet.failWith = 'no share target';
      await pump( tester );
      await tapAndWait( tester, share, snackShown );

      expectRedSnack( tester, 'Share failed: ' );
    } );
  } );
}
