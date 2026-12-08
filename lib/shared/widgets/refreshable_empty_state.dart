/// The empty-list notice that can still be pulled to refresh.
library;

import 'package:flutter/material.dart';

/// A centred line of text in a scrollable body, so pull-to-refresh works with no rows.
class RefreshableEmptyState extends StatelessWidget {
  /// The text saying what is missing.
  final String message;

  /// Called when the body is pulled down.
  final RefreshCallback onRefresh;

  /// Creates the empty state for [message].
  const RefreshableEmptyState( { super.key, required this.message, required this.onRefresh } );

  @override
  Widget build( BuildContext context ) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all( 32 ),
            child: Center( child: Text( message ) ),
          ),
        ],
      ),
    );
  }
}
