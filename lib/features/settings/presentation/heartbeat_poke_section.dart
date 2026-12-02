import 'package:flutter/material.dart';

import '../../../core/testing/test_keys.dart';
import '../data/heartbeat_poke_repository.dart';
import 'admin_gated_section_state.dart';

/// The "Stop poke" switch: turn the fleet's heartbeat stop poke on or off.
///
/// The state is never cached, because any client can flip it.
/// It is re-read when the screen opens and on each foreground.
class HeartbeatPokeSection extends StatefulWidget {
  /// Where the switch is read and written.
  final HeartbeatPokeRepository repository;

  /// Creates the section over [repository].
  const HeartbeatPokeSection( { super.key, required this.repository } );

  @override
  State<HeartbeatPokeSection> createState() => _HeartbeatPokeSectionState();
}

class _HeartbeatPokeSectionState extends State<HeartbeatPokeSection>
    with WidgetsBindingObserver, AdminGatedSectionState<HeartbeatPokeSection, HeartbeatPokeState> {

  // Once a write is refused as admin-only, the switch stays disabled until the screen is reopened.
  // A read succeeds for every user, so a later good read says nothing about the account's role.
  @override
  bool get stickyAdminOnly => true;

  @override
  Future<HeartbeatPokeState> readState() => widget.repository.getState();

  @override
  SectionFailure? serverFailure( Object error ) =>
      error is HeartbeatPokeException ? ( adminOnly: error.isAdminOnly, message: error.message ) : null;

  Future<void> _setPokeOn( bool on ) => runGuarded( () async {
    serverState = await widget.repository.setMuted( !on );
  } );

  String _statusText( BuildContext context ) {
    final s = serverState;
    if ( s == null ) return busy ? "Checking…" : "Unknown";
    if ( !s.muted )  return "On";
    final who  = s.setBy == null ? "" : " by ${s.setBy}";
    final when = s.setAt == null ? "" : " at ${MaterialLocalizations.of( context )
        .formatTimeOfDay( TimeOfDay.fromDateTime( s.setAt! ) )}";
    return "Muted$who$when";
  }

  @override
  Widget build( BuildContext context ) {
    final known = serverState != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key       : const Key( TestKeys.heartbeatPokeSwitch ),
          secondary : const Icon( Icons.monitor_heart_outlined ),
          title     : const Text( "Stop poke" ),
          subtitle  : Text( _statusText( context ),
                            key: const Key( TestKeys.heartbeatPokeStatus ) ),
          value     : known && !serverState!.muted,
          onChanged : known && !adminOnly && !busy ? _setPokeOn : null,
        ),
        if ( adminOnly )
          const Padding(
            padding : EdgeInsets.symmetric( horizontal: 16 ),
            child   : Text( "Admin only — this account cannot change the stop poke.",
                            key: Key( TestKeys.heartbeatPokeAdminOnly ) ),
          ),
        if ( errorText != null )
          Padding(
            padding : const EdgeInsets.symmetric( horizontal: 16 ),
            child   : Text( errorText!,
                key   : const Key( TestKeys.heartbeatPokeError ),
                style : TextStyle( color: Theme.of( context ).colorScheme.error ) ),
          ),
        const Divider(),
      ],
    );
  }
}
