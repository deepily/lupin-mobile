import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/shared/widgets/collapsible_group.dart';
import 'package:lupin_mobile/shared/widgets/group_disclosure_row.dart';
import 'package:lupin_mobile/shared/widgets/icon_notice.dart';
import 'package:lupin_mobile/shared/widgets/settings_section_header.dart';

Widget _host( Widget child ) => MaterialApp( home: Scaffold( body: SingleChildScrollView( child: child ) ) );

/// The widgets that replaced duplicated private widgets across panes.
void main() {
  group( 'CollapsibleGroup', () {
    Widget group( { bool open = false, EdgeInsetsGeometry? pad } ) => _host( CollapsibleGroup(
          key               : const Key( 'g1' ),
          togglePrefix      : 'toggle-',
          count             : 3,
          initiallyExpanded : open,
          childPadding      : pad,
          summary           : const Text( 'latest' ),
          children          : const [ Text( 'one' ), Text( 'two' ) ],
        ) );

    testWidgets( 'folded: shows the summary and the count, hides the children', ( t ) async {
      await t.pumpWidget( group() );
      expect( find.text( 'latest' ), findsOneWidget );
      expect( find.text( '×3' ), findsOneWidget );
      expect( find.text( 'one' ), findsNothing );
    } );

    testWidgets( 'the toggle key is the prefix plus the widget key', ( t ) async {
      await t.pumpWidget( group() );
      expect( find.byKey( Key( 'toggle-${const Key( 'g1' )}' ) ), findsOneWidget );
    } );

    testWidgets( 'a tap opens it in place and swaps the summary for the children', ( t ) async {
      await t.pumpWidget( group() );
      await t.tap( find.byKey( Key( 'toggle-${const Key( 'g1' )}' ) ) );
      await t.pump();
      expect( find.text( 'latest' ), findsNothing );
      expect( find.text( 'one' ), findsOneWidget );
      expect( find.text( 'two' ), findsOneWidget );
    } );

    testWidgets( 'initiallyExpanded starts open', ( t ) async {
      await t.pumpWidget( group( open: true ) );
      expect( find.text( 'one' ), findsOneWidget );
    } );

    testWidgets( 'childPadding wraps each open child', ( t ) async {
      await t.pumpWidget( group( open: true, pad: const EdgeInsets.only( top: 8 ) ) );
      final padding = t.widget<Padding>( find.ancestor( of: find.text( 'one' ), matching: find.byType( Padding ) ).first );
      expect( padding.padding, const EdgeInsets.only( top: 8 ) );
    } );
  } );

  group( 'GroupDisclosureRow', () {
    testWidgets( 'taps through, announces its label and meets the 48 dp floor', ( t ) async {
      var taps = 0;
      await t.pumpWidget( _host( GroupDisclosureRow(
        toggleKey     : const Key( 'row' ),
        semanticLabel : 'tiffany, 2 tasks',
        expanded      : false,
        onToggle      : () => taps++,
        label         : 'tiffany',
        trailing      : const Text( '2' ),
      ) ) );
      expect( t.getSize( find.byKey( const Key( 'row' ) ) ).height, greaterThanOrEqualTo( kMinInteractiveDimension ) );
      expect( find.bySemanticsLabel( 'tiffany, 2 tasks' ), findsOneWidget );
      await t.tap( find.byKey( const Key( 'row' ) ) );
      expect( taps, 1 );
    } );

    test( 'textInset is gutter + chevron + gap', () {
      expect( GroupDisclosureRow.textInset, 44 );
    } );
  } );

  group( 'IconNotice', () {
    testWidgets( 'shows only what it is given', ( t ) async {
      await t.pumpWidget( _host( const IconNotice( icon: Icons.cloud_off, title: Text( 'T' ), detail: Text( 'D' ) ) ) );
      expect( find.byIcon( Icons.cloud_off ), findsOneWidget );
      expect( find.text( 'T' ), findsOneWidget );
      expect( find.text( 'D' ), findsOneWidget );
      expect( find.byType( FilledButton ), findsNothing );
    } );

    testWidgets( 'an action is shown below the detail', ( t ) async {
      await t.pumpWidget( _host( IconNotice(
        icon   : Icons.error_outline,
        detail : const Text( 'D' ),
        action : FilledButton( onPressed: () {}, child: const Text( 'Again' ) ),
      ) ) );
      expect( find.text( 'Again' ), findsOneWidget );
    } );
  } );

  testWidgets( 'SettingsSectionHeader shows its text', ( t ) async {
    await t.pumpWidget( _host( const SettingsSectionHeader( 'Global' ) ) );
    expect( find.text( 'Global' ), findsOneWidget );
  } );
}
