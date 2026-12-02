/// Shared state for the settings sections over one admin-only server switch.
library;

import 'package:flutter/widgets.dart';

/// What a section's own server exception says about a failed call.
typedef SectionFailure = ( { bool adminOnly, String message } );

/// Busy, error and admin-only bookkeeping for one server-held setting of type [S].
///
/// The setting is never cached: it is read when the section opens and again on each foreground.
///
/// Requires:
///   - the state class also mixes in [WidgetsBindingObserver], before this mixin
///
/// Ensures:
///   - no path through [runGuarded] can crash the screen
///   - a refused call leaves the last state the server reported
mixin AdminGatedSectionState<W extends StatefulWidget, S> on State<W>, WidgetsBindingObserver {

  /// The last state the server reported; null until the first read lands.
  S?      serverState;

  /// The failure text to show; null when the last call succeeded or was refused as admin-only.
  String? errorText;

  /// True once the server refused a call as admin-only.
  bool    adminOnly = false;

  /// True while a call is in flight, and from the start until the first read finishes.
  bool    busy      = true;

  /// True keeps [adminOnly] set until the section is rebuilt, even after a later success.
  ///
  /// Set it when reads succeed for every user, so a good read says nothing about the role.
  bool get stickyAdminOnly;

  /// Reads the setting from the server.
  Future<S> readState();

  /// Describes [error] when it is this section's own server exception, else null.
  SectionFailure? serverFailure( Object error );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver( this );
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver( this );
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState( AppLifecycleState state ) {
    if ( state == AppLifecycleState.resumed ) refresh();
  }

  /// Re-reads the setting into [serverState].
  Future<void> refresh() => runGuarded( () async {
    serverState = await readState();
  } );

  /// Runs [action] with busy, error and 403 handling in one place.
  Future<void> runGuarded( Future<void> Function() action ) async {
    setState( () { busy = true; errorText = null; } );
    try {
      await action();
      if ( !stickyAdminOnly && mounted ) setState( () => adminOnly = false );
    } catch ( e ) {
      if ( !mounted ) return;
      final failure = serverFailure( e );
      setState( () {
        if ( failure == null ) {
          errorText = "$e";
        } else {
          adminOnly = ( stickyAdminOnly && adminOnly ) || failure.adminOnly;
          errorText = failure.adminOnly ? null : failure.message;
        }
      } );
    } finally {
      if ( mounted ) setState( () => busy = false );
    }
  }
}
