import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/shared/widgets/error_notice_banner.dart";
import "package:lupin_mobile/shared/widgets/error_retry_view.dart";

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
}
