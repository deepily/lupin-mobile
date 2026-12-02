import 'package:flutter/material.dart';

import '../../../core/testing/test_keys.dart';
import '../data/push_pause_repository.dart';
import 'admin_gated_section_state.dart';

/// The "Pause push from server" controls: stop wake-up pushes for a chosen time.
///
/// The state is never cached, because the pause lives in server memory.
/// A restart clears it, so it is re-read when the screen opens and on each foreground.
class PushPauseSection extends StatefulWidget {
  /// Where the pause is read and written.
  final PushPauseRepository repository;

  /// Creates the section over [repository].
  const PushPauseSection( { super.key, required this.repository } );

  /// The durations offered; null minutes means until resumed.
  static const List<( String, int? )> durations = [
    ( "30 min",           30 ),
    ( "1 h",              60 ),
    ( "2 h",             120 ),
    ( "8 h",             480 ),
    ( "24 h",           1440 ),
    ( "Until I resume", null ),
  ];

  @override
  State<PushPauseSection> createState() => _PushPauseSectionState();
}

class _PushPauseSectionState extends State<PushPauseSection>
    with WidgetsBindingObserver, AdminGatedSectionState<PushPauseSection, PushPauseState> {

  // A good call after a refusal clears the admin-only notice.
  @override
  bool get stickyAdminOnly => false;

  @override
  Future<PushPauseState> readState() => widget.repository.getState();

  @override
  SectionFailure? serverFailure( Object error ) =>
      error is PushPauseException ? ( adminOnly: error.isAdminOnly, message: error.message ) : null;

  Future<void> _pause( int? minutes ) => runGuarded( () async {
    await widget.repository.pause( minutes: minutes );
    serverState = await widget.repository.getState();
  } );

  Future<void> _resume() => runGuarded( () async {
    await widget.repository.resume();
    serverState = await widget.repository.getState();
  } );

  String _statusText( BuildContext context ) {
    final s = serverState;
    if ( s == null )   return busy ? "Checking…" : "Unknown";
    if ( !s.paused )   return "On";
    if ( s.resumesAt == null ) return "Paused until resumed";
    final t = MaterialLocalizations.of( context )
        .formatTimeOfDay( TimeOfDay.fromDateTime( s.resumesAt! ) );
    return "Paused until $t";
  }

  @override
  Widget build( BuildContext context ) {
    final enabled = !adminOnly && !busy;
    final paused  = serverState?.paused ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading  : const Icon( Icons.pause_circle_outline ),
          title    : const Text( "Pause push from server" ),
          subtitle : Text( _statusText( context ), key: const Key( TestKeys.pushPauseStatus ) ),
        ),
        if ( adminOnly )
          const Padding(
            padding : EdgeInsets.symmetric( horizontal: 16 ),
            child   : Text( "Admin only — this account cannot pause push.",
                            key: Key( TestKeys.pushPauseAdminOnly ) ),
          ),
        if ( errorText != null )
          Padding(
            padding : const EdgeInsets.symmetric( horizontal: 16 ),
            child   : Text( errorText!,
                key   : const Key( TestKeys.pushPauseError ),
                style : TextStyle( color: Theme.of( context ).colorScheme.error ) ),
          ),
        Padding(
          padding : const EdgeInsets.symmetric( horizontal: 16 ),
          child   : Wrap(
            spacing: 8,
            children: [
              for ( final d in PushPauseSection.durations )
                ActionChip(
                  key       : Key( TestKeys.pushPauseDuration( d.$2 ) ),
                  label     : Text( d.$1 ),
                  onPressed : enabled ? () => _pause( d.$2 ) : null,
                ),
            ],
          ),
        ),
        Padding(
          padding : const EdgeInsets.fromLTRB( 16, 8, 16, 0 ),
          child   : Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              key       : const Key( TestKeys.pushPauseResume ),
              onPressed : enabled && paused ? _resume : null,
              child     : const Text( "Resume" ),
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}
