import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/pane_visibility_mixin.dart';

/// Starts a screen's bloc on the first frame and reports it hidden on dispose.
///
/// The bloc is saved in `didChangeDependencies()` and used in `dispose()`.
/// `context.read` inside `dispose()` throws, so `onPaneHidden()` would never run.
/// The bloc's timer or watch would then outlive the route.
///
/// Requires:
///   - B is provided above the screen and is route-scoped, not an app-root singleton
///
/// Ensures:
///   - on the first frame, [startPaneBloc] runs and then `onPaneVisible()`, unless the
///     screen was disposed first
///   - on dispose, `onPaneHidden()` runs before the host's own teardown continues
mixin PaneVisibilityBinding<W extends StatefulWidget, B extends PaneVisibilityMixin<dynamic, dynamic>>
    on State<W> {
  late final B _paneBloc;

  /// The bloc this screen is bound to; valid after the first `didChangeDependencies`.
  B get paneBloc => _paneBloc;

  /// Starts the bloc's own machinery, such as its poll timer or its watch.
  ///
  /// Runs on the first frame, just before the bloc is told the pane is visible.
  void startPaneBloc( B bloc );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _paneBloc = context.read<B>();
  }

  @override
  void initState() {
    super.initState();
    // Deferred to the first frame: `initState` runs before `didChangeDependencies`, so the
    // bloc is not resolved yet.
    WidgetsBinding.instance.addPostFrameCallback( ( _ ) {
      if ( !mounted ) return;
      startPaneBloc( _paneBloc );
      // The route says the pane is on screen. The mixin then refreshes or catches up once
      // and holds that while the app stays foregrounded.
      _paneBloc.onPaneVisible();
    } );
  }

  @override
  void dispose() {
    // Uses the saved reference, so neither the timer nor the in-flight request outlives
    // the route.
    _paneBloc.onPaneHidden();
    super.dispose();
  }
}
