import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/shared/widgets/confirm_sheet.dart";

/// Pumps a button that opens the dialog and records what it returned.
Future<List<bool>> _pumpOpener( WidgetTester tester ) async {
  final answers = <bool>[];
  await tester.pumpWidget( MaterialApp( home: Scaffold( body: Builder(
    builder: ( context ) => TextButton(
      onPressed: () async => answers.add( await showConfirmDialog(
        context,
        dialogKey : const Key( "dlg" ),
        title     : const Text( "Go?" ),
        content   : const Text( "really" ),
        noKey     : const Key( "no" ),
        noLabel   : "Cancel",
        yesKey    : const Key( "yes" ),
        yesLabel  : "Go",
      ) ),
      child: const Text( "open" ),
    ),
  ) ) ) );
  await tester.tap( find.text( "open" ) );
  await tester.pumpAndSettle();
  return answers;
}

void main() {
  testWidgets( "showConfirmDialog shows the title, content and both labels under the given keys", ( tester ) async {
    await _pumpOpener( tester );

    expect( find.byKey( const Key( "dlg" ) ), findsOneWidget );
    expect( find.text( "Go?" ), findsOneWidget );
    expect( find.text( "really" ), findsOneWidget );
    expect( find.descendant( of: find.byKey( const Key( "no" ) ),  matching: find.text( "Cancel" ) ), findsOneWidget );
    expect( find.descendant( of: find.byKey( const Key( "yes" ) ), matching: find.text( "Go" ) ),     findsOneWidget );
  } );

  testWidgets( "showConfirmDialog returns true for the confirm button", ( tester ) async {
    final answers = await _pumpOpener( tester );
    await tester.tap( find.byKey( const Key( "yes" ) ) );
    await tester.pumpAndSettle();
    expect( answers, [ true ] );
  } );

  testWidgets( "showConfirmDialog returns false for the decline button", ( tester ) async {
    final answers = await _pumpOpener( tester );
    await tester.tap( find.byKey( const Key( "no" ) ) );
    await tester.pumpAndSettle();
    expect( answers, [ false ] );
  } );

  testWidgets( "showConfirmDialog returns false when dismissed outside the dialog", ( tester ) async {
    final answers = await _pumpOpener( tester );
    await tester.tapAt( const Offset( 5, 5 ) );
    await tester.pumpAndSettle();
    expect( answers, [ false ] );
  } );
}
