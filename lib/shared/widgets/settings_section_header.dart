/// The heading above one section of a settings list.
library;

import 'package:flutter/material.dart';

/// A section title in the primary colour, padded to sit above a settings tile.
class SettingsSectionHeader extends StatelessWidget {
  /// The section's title.
  final String text;

  /// Creates a header reading [text].
  const SettingsSectionHeader( this.text, { super.key } );

  @override
  Widget build( BuildContext context ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB( 16, 16, 16, 8 ),
      child: Text(
        text,
        style: Theme.of( context ).textTheme.labelLarge?.copyWith(
          color: Theme.of( context ).colorScheme.primary,
        ),
      ),
    );
  }
}
