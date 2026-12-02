import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/features/notifications/presentation/notification_card_body.dart";

Future<void> _pump( WidgetTester tester, Widget child ) =>
    tester.pumpWidget( MaterialApp( home: Scaffold( body: child ) ) );

void main() {
  testWidgets( "TintedStatusChip reads its label in its colour", ( tester ) async {
    await _pump( tester, const TintedStatusChip( label: "high", color: Colors.orange ) );

    expect( tester.widget<Text>( find.text( "high" ) ).style?.color, Colors.orange );
    final chip = tester.widget<Chip>( find.byType( Chip ) );
    expect( chip.side?.color, Colors.orange );
    expect( chip.backgroundColor, Colors.orange.withValues( alpha: 0.15 ) );
  } );

  testWidgets( "NotificationCardBody shows title and message, and no Respond without an id", ( tester ) async {
    await _pump( tester, const NotificationCardBody(
      title        : "Heads up",
      titleStyle   : null,
      message      : "the build finished",
      abstractText : null,
      respondToId  : null,
      responseType : null,
    ) );

    expect( find.text( "Heads up" ), findsOneWidget );
    expect( find.text( "the build finished" ), findsOneWidget );
    expect( find.text( "Respond" ), findsNothing );
  } );

  testWidgets( "NotificationCardBody hides an empty title", ( tester ) async {
    await _pump( tester, const NotificationCardBody(
      title        : "",
      titleStyle   : null,
      message      : "only the message",
      abstractText : null,
      respondToId  : null,
      responseType : null,
    ) );

    expect( find.byType( Text ), findsOneWidget );
  } );

  testWidgets( "NotificationCardBody shows a keyed Respond button when given an id", ( tester ) async {
    await _pump( tester, const NotificationCardBody(
      title        : null,
      titleStyle   : null,
      message      : "answer me",
      abstractText : null,
      respondToId  : "n-1",
      responseType : "yes_no",
      respondKey   : Key( "respond" ),
    ) );

    expect( find.descendant( of: find.byKey( const Key( "respond" ) ), matching: find.text( "Respond" ) ),
            findsOneWidget );
  } );
}
