import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/fleet/domain/pane_visibility_mixin.dart';
import 'package:lupin_mobile/features/fleet/presentation/pane_visibility_binding.dart';

/// A visibility-only host that counts its active transitions.
class _CountingBloc extends Bloc<int, int> with PaneVisibilityMixin<int, int> {
  final StreamController<AppLifecycleState> lifecycle;

  int starts    = 0;
  int actives   = 0;
  int inactives = 0;

  _CountingBloc( this.lifecycle ) : super( 0 );

  @override
  Stream<AppLifecycleState> get lifecycleStream => lifecycle.stream;

  @override
  void onActiveChanged( { required bool active, required bool refreshNow } ) {
    if ( active ) { actives++; } else { inactives++; }
  }
}

/// A screen that reads the theme in build, as the fleet status and live console screens do.
class _ThemedPane extends StatefulWidget {
  const _ThemedPane();

  @override
  State<_ThemedPane> createState() => _ThemedPaneState();
}

class _ThemedPaneState extends State<_ThemedPane>
    with PaneVisibilityBinding<_ThemedPane, _CountingBloc> {
  @override
  void startPaneBloc( _CountingBloc bloc ) {
    bloc.starts++;
    bloc.startVisibility();
  }

  @override
  Widget build( BuildContext context ) {
    return ColoredBox( color: Theme.of( context ).colorScheme.surface );
  }
}

void main() {
  late StreamController<AppLifecycleState> lifecycle;
  late _CountingBloc bloc;

  setUp( () {
    lifecycle = StreamController<AppLifecycleState>.broadcast();
    bloc      = _CountingBloc( lifecycle );
  } );

  tearDown( () async {
    await bloc.close();
    await lifecycle.close();
  } );

  Widget app( ThemeData theme, { bool showPane = true } ) => MaterialApp(
        theme : theme,
        home  : BlocProvider<_CountingBloc>.value(
          value : bloc,
          child : showPane ? const _ThemedPane() : const SizedBox(),
        ),
      );

  testWidgets( "a theme change while the pane is open does not throw", ( tester ) async {
    await tester.pumpWidget( app( ThemeData.light() ) );
    await tester.pump();
    expect( bloc.starts, 1 );
    expect( bloc.isPaneActive, isTrue );

    // Re-runs didChangeDependencies on the pane's State.
    await tester.pumpWidget( app( ThemeData.dark() ) );
    await tester.pumpAndSettle();
    expect( tester.takeException(), isNull );

    expect( bloc.starts, 1, reason: "the bloc is started once, not per dependency change" );
    expect( bloc.actives, 1 );
    expect( bloc.isPaneActive, isTrue );
  } );

  testWidgets( "leaving the pane after a theme change still reports it hidden", ( tester ) async {
    await tester.pumpWidget( app( ThemeData.light() ) );
    await tester.pump();
    await tester.pumpWidget( app( ThemeData.dark() ) );
    await tester.pumpAndSettle();

    await tester.pumpWidget( app( ThemeData.dark(), showPane: false ) );
    expect( tester.takeException(), isNull );
    expect( bloc.isPaneActive, isFalse );
    expect( bloc.inactives, 1 );
  } );
}
