/// The red notice box that the task, holding and broadcast panes show.
library;

import 'package:flutter/material.dart';

/// An error-coloured box that a screen reader announces when it appears.
///
/// The live-region flag is merged onto the node that carries the words.
/// Focus is usually still on the pressed button, so nothing else would announce the text.
class ErrorNoticeBanner extends StatelessWidget {
  /// The notice text.
  final String message;

  /// Space inside the box.
  final EdgeInsetsGeometry padding;

  /// Space outside the box.
  final EdgeInsetsGeometry? margin;

  /// A fixed width; null leaves the width to the parent.
  final double? width;

  /// True to colour the text with `onErrorContainer`.
  ///
  /// False keeps the default text colour.
  final bool onContainerText;

  /// Called by a close button at the end of the box; null shows no button.
  ///
  /// The button sits outside the announced node, so the reader still hears only the words.
  final VoidCallback? onDismiss;

  /// Creates the notice box for [message].
  const ErrorNoticeBanner( {
    super.key,
    required this.message,
    this.padding = const EdgeInsets.all( 12 ),
    this.margin,
    this.width,
    this.onContainerText = false,
    this.onDismiss,
  } );

  @override
  Widget build( BuildContext context ) {
    final Widget text = Text(
      message,
      style: onContainerText ? TextStyle( color: Theme.of( context ).colorScheme.onErrorContainer ) : null,
    );
    if ( onDismiss == null ) return _announced( _box( context, text ) );

    // Only the words are announced; merging the button in would read it as part of the notice.
    return _box( context, Row(
      children: [
        Expanded( child: _announced( text ) ),
        IconButton( icon: const Icon( Icons.close ), onPressed: onDismiss ),
      ],
    ) );
  }

  Widget _announced( Widget child ) => MergeSemantics( child: Semantics( liveRegion: true, child: child ) );

  Widget _box( BuildContext context, Widget child ) => Container(
    width   : width,
    margin  : margin,
    padding : padding,
    color   : Theme.of( context ).colorScheme.errorContainer,
    child   : child,
  );
}
