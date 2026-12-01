/// The live-seat model for the active-sessions list, used by broadcast and focus mode.
library;

import 'package:equatable/equatable.dart';

import '../../core/utils/json_fields.dart';
import '../../features/notifications/data/voice_persona.dart';

/// One live Claude Code seat, including a seat that never sent a notification.
///
/// The broadcast pane counts these as recipients and shows their persona chips.
/// Focus mode adds them to its rail. A null [senderId] means an older server,
/// so the seat is listed but cannot be addressed.
class ActiveSession extends Equatable {
  /// The session id.
  final String  sessionId;

  /// The sender id, `<address>#<8hex>`.
  final String? senderId;

  /// The persona name.
  final String? personaName;

  /// The persona's icon.
  final String? personaIcon;

  /// The persona's colour.
  final String? personaColor;

  /// When the server last saw the session, as an ISO timestamp.
  final String? lastSeenIso;

  /// Whether the session has speakerphone on.
  final bool    speakerphoneOn;

  /// Creates a session.
  const ActiveSession( {
    required this.sessionId,
    this.senderId,
    this.personaName,
    this.personaIcon,
    this.personaColor,
    this.lastSeenIso,
    this.speakerphoneOn = false,
  } );

  /// Builds a session from one entry of the `sessions` list.
  ///
  /// Ensures:
  ///   - sessionId is non-null, falling back to the empty string
  ///   - every other field preserves its absence as null rather than a placeholder
  factory ActiveSession.fromJson( Map<String, dynamic> json ) {
    return ActiveSession(
      sessionId      : json[ 'session_id' ]?.toString() ?? '',
      senderId       : json[ 'sender_id' ]?.toString(),
      personaName    : json[ 'persona_name' ]?.toString(),
      personaIcon    : json[ 'persona_icon' ]?.toString(),
      personaColor   : json[ 'persona_color' ]?.toString(),
      lastSeenIso    : json[ 'last_seen_iso' ]?.toString(),
      speakerphoneOn : json[ 'speakerphone_on' ] == true,
    );
  }

  /// What the confirm modal puts on a chip: the persona name, else the session id.
  String get label => personaName ?? sessionId;

  /// The persona built from the flat persona fields, or null when the seat has no name.
  VoicePersona? get persona {
    final name = personaName;
    if ( name == null || name.isEmpty ) return null;
    return VoicePersona( name: name, icon: personaIcon, color: personaColor );
  }

  /// [lastSeenIso] as a time, or null when absent or unreadable.
  DateTime? get lastSeen => parseDateTime( lastSeenIso );

  @override
  List<Object?> get props =>
      [ sessionId, senderId, personaName, personaIcon, personaColor, lastSeenIso, speakerphoneOn ];
}

/// The recipient roster.
///
/// An empty roster is a legitimate answer, not an error. Nobody online is the ordinary state
/// at 3am, and it is the case the Send button's second condition exists for. A roster that
/// threw on empty would turn "nobody is listening" into a failure banner.
class ActiveSessionRoster extends Equatable {
  /// The live sessions.
  final List<ActiveSession> sessions;

  /// Creates a roster.
  const ActiveSessionRoster( this.sessions );

  /// An empty roster.
  const ActiveSessionRoster.empty() : sessions = const [];

  /// Parses the response body; a missing or malformed `sessions` yields an empty roster.
  factory ActiveSessionRoster.fromJson( Map<String, dynamic> json ) {
    final raw = json[ 'sessions' ];
    if ( raw is! List ) return const ActiveSessionRoster.empty();

    return ActiveSessionRoster(
      raw
          .whereType<Map>()
          .map( ( e ) => ActiveSession.fromJson( Map<String, dynamic>.from( e ) ) )
          .toList(),
    );
  }

  /// How many sessions are live.
  int  get count   => sessions.length;

  /// True when nobody is live.
  bool get isEmpty => sessions.isEmpty;

  @override
  List<Object?> get props => [ sessions ];
}
