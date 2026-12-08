import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/shared/widgets/error_notice_banner.dart";
import "package:lupin_mobile/shared/widgets/error_retry_view.dart";
import "package:lupin_mobile/shared/widgets/refreshable_empty_state.dart";
import "package:lupin_mobile/shared/widgets/section_header_row.dart";

Future<void> _pump( WidgetTester tester, Widget child ) =>
    tester.pumpWidget( MaterialApp( home: Scaffold( body: child ) ) );

void main() {
  testWidgets( "ErrorRetryView shows the message and Retry calls back", ( tester ) async {
    var retries = 0;
    await _pump( tester, ErrorRetryView( message: "boom", onRetry: () => retries++ ) );

    expect( find.text( "boom" ), findsOneWidget );
    expect( find.byIcon( Icons.error_outline ), findsNothing );
    await tester.tap( find.text( "Retry" ) );
    expect( retries, 1 );
  } );

  testWidgets( "ErrorRetryView adds the icon on request", ( tester ) async {
    await _pump( tester, ErrorRetryView( message: "boom", onRetry: () {}, showIcon: true ) );

    expect( find.byIcon( Icons.error_outline ), findsOneWidget );
  } );

  testWidgets( "ErrorNoticeBanner announces its words as a live region", ( tester ) async {
    final semantics = tester.ensureSemantics();
    await _pump( tester, const ErrorNoticeBanner( key: Key( "n" ), message: "refused" ) );

    expect(
      tester.getSemantics( find.byKey( const Key( "n" ) ) ),
      matchesSemantics( label: "refused", isLiveRegion: true ),
    );
    semantics.dispose();
  } );

  testWidgets( "ErrorNoticeBanner colours its text from onErrorContainer only when asked", ( tester ) async {
    await _pump( tester, const Column( children: [
      ErrorNoticeBanner( message: "plain" ),
      ErrorNoticeBanner( message: "tinted", onContainerText: true ),
    ] ) );

    final scheme = Theme.of( tester.element( find.text( "plain" ) ) ).colorScheme;
    expect( tester.widget<Text>( find.text( "plain" ) ).style, isNull );
    expect( tester.widget<Text>( find.text( "tinted" ) ).style?.color, scheme.onErrorContainer );
  } );

  testWidgets( "ErrorNoticeBanner shows no close button without onDismiss", ( tester ) async {
    await _pump( tester, const ErrorNoticeBanner( message: "plain" ) );
    expect( find.byIcon( Icons.close ), findsNothing );
  } );

  testWidgets( "ErrorNoticeBanner's close button calls onDismiss", ( tester ) async {
    var dismissed = 0;
    await _pump( tester, ErrorNoticeBanner( message: "boom", onDismiss: () => dismissed++ ) );

    await tester.tap( find.byIcon( Icons.close ) );
    expect( dismissed, 1 );
  } );

  testWidgets( "a dismissible ErrorNoticeBanner still announces only its words", ( tester ) async {
    final semantics = tester.ensureSemantics();
    await _pump( tester, ErrorNoticeBanner( message: "refused", onDismiss: () {} ) );

    expect(
      tester.getSemantics( find.text( "refused" ) ),
      matchesSemantics( label: "refused", isLiveRegion: true ),
    );
    semantics.dispose();
  } );

  testWidgets( "RefreshableEmptyState refreshes when pulled down", ( tester ) async {
    var pulls = 0;
    await _pump( tester, RefreshableEmptyState( message: "nothing", onRefresh: () async => pulls++ ) );

    await tester.fling( find.text( "nothing" ), const Offset( 0, 300 ), 1000 );
    await tester.pumpAndSettle();
    expect( pulls, 1 );
  } );

  testWidgets( "SectionHeaderRow shows the count only when given one", ( tester ) async {
    await _pump( tester, const Column( children: [
      SectionHeaderRow( icon: Icons.domain, iconSize: 18, title: "swe" ),
      SectionHeaderRow( icon: Icons.calendar_today, iconSize: 14, title: "today", count: 3 ),
    ] ) );

    expect( find.text( "(3)" ), findsOneWidget );
    expect( find.textContaining( "(" ), findsOneWidget );
  } );
}
