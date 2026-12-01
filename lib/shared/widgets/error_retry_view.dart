/// The full-pane error with a Retry button, shared by the list screens.
library;

import 'package:flutter/material.dart';

/// A centred error message over a button that retries the load.
class ErrorRetryView extends StatelessWidget {
  /// The error text shown to the user.
  final String message;

  /// Called when Retry is pressed.
  final VoidCallback onRetry;

  /// Whether to show an error icon, which also gives the button the tonal style.
  final bool showIcon;

  /// Creates the error view for [message].
  const ErrorRetryView( { super.key, required this.message, required this.onRetry, this.showIcon = false } );

  @override
  Widget build( BuildContext context ) {
    const label = Text( "Retry" );
    return Center(
      child: Padding(
        padding: const EdgeInsets.all( 24 ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if ( showIcon ) ...const [ Icon( Icons.error_outline, size: 48 ), SizedBox( height: 12 ) ],
            Text( message, textAlign: TextAlign.center ),
            const SizedBox( height: 12 ),
            showIcon
                ? FilledButton.tonal( onPressed: onRetry, child: label )
                : FilledButton( onPressed: onRetry, child: label ),
          ],
        ),
      ),
    );
  }
}
