/// The middle of a notification card, shared by the conversation and by-date screens.
library;

import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../docs/data/doc_repository.dart';
import '../../docs/presentation/abstract_body.dart';
import 'interactive_prompt_sheet.dart';
import 'podcast_done_actions.dart';

/// A compact chip whose border and text take [color] and whose fill is a faint tint of it.
class TintedStatusChip extends StatelessWidget {
  /// The chip's word, such as a priority or a delivery state.
  final String label;

  /// The colour the chip is tinted with.
  final Color color;

  /// Creates a chip that reads [label] in [color].
  const TintedStatusChip( { super.key, required this.label, required this.color } );

  @override
  Widget build( BuildContext context ) {
    return Chip(
      visualDensity   : VisualDensity.compact,
      backgroundColor : color.withValues( alpha: 0.15 ),
      side            : BorderSide( color: color ),
      label           : Text( label, style: TextStyle( color: color, fontSize: 11 ) ),
    );
  }
}

/// Title, message, abstract and Respond button, in that order.
///
/// Each card keeps its own header and footer.
///
/// Requires:
///   - [respondToId] is null or the notification id that a reply goes to
///
/// Ensures:
///   - the title shows only when it is non-empty, and the abstract likewise
///   - the Respond button shows only when [respondToId] is given
class NotificationCardBody extends StatelessWidget {
  /// The bold line above the message; null or empty shows nothing.
  final String? title;

  /// The style for [title].
  final TextStyle? titleStyle;

  /// The message text.
  final String message;

  /// The markdown abstract; null or empty shows nothing.
  final String? abstractText;

  /// The notification id the Respond button answers; null hides the button.
  final String? respondToId;

  /// The kind of reply the Respond sheet asks for; null means open-ended.
  final String? responseType;

  /// A key for the Respond button.
  final Key? respondKey;

  /// The space below the title; zero leaves no spacer.
  final double titleGap;

  /// The space above the abstract.
  final double abstractGap;

  /// Creates the shared middle of a notification card.
  const NotificationCardBody( {
    super.key,
    required this.title,
    required this.titleStyle,
    required this.message,
    required this.abstractText,
    required this.respondToId,
    required this.responseType,
    this.respondKey,
    this.titleGap    = 4,
    this.abstractGap = 8,
  } );

  @override
  Widget build( BuildContext context ) {
    return Column(
      mainAxisSize       : MainAxisSize.min,
      crossAxisAlignment : CrossAxisAlignment.start,
      children           : [
        if ( title != null && title!.isNotEmpty ) ...[
          Text( title!, style: titleStyle ),
          if ( titleGap > 0 ) SizedBox( height: titleGap ),
        ],
        Text( message ),
        if ( abstractText != null && abstractText!.isNotEmpty ) ...[
          SizedBox( height: abstractGap ),
          AbstractBody(
            abstractText : abstractText,
            repository   : ServiceLocator.instance<DocRepository>(),
          ),
          PodcastDoneActions( abstractText: abstractText ),
        ],
        if ( respondToId != null ) ...[
          const SizedBox( height: 12 ),
          FilledButton.tonalIcon(
            key       : respondKey,
            onPressed : () => InteractivePromptSheet.show(
              context        : context,
              notificationId : respondToId!,
              responseType   : responseType ?? "open_ended",
              options        : null,
            ),
            icon  : const Icon( Icons.touch_app_outlined ),
            label : const Text( "Respond" ),
          ),
        ],
      ],
    );
  }
}
