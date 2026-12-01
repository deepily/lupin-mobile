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

  /// Creates the notice box for [message].
  const ErrorNoticeBanner( {
    super.key,
    required this.message,
    this.padding = const EdgeInsets.all( 12 ),
    this.margin,
    this.width,
    this.onContainerText = false,
  } );

  @override
  Widget build( BuildContext context ) {
    return MergeSemantics(
      child : Semantics(
        liveRegion : true,
        child      : Container(
          width   : width,
          margin  : margin,
          padding : padding,
          color   : Theme.of( context ).colorScheme.errorContainer,
          child   : Text(
            message,
            style: onContainerText ? TextStyle( color: Theme.of( context ).colorScheme.onErrorContainer ) : null,
          ),
        ),
      ),
    );
  }
}
