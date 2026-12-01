/// The header row above one group in a grouped list.
library;

import 'package:flutter/material.dart';

/// A small icon and a group title, with an optional count after the title.
class SectionHeaderRow extends StatelessWidget {
  /// The icon before the title.
  final IconData icon;

  /// Icon size in logical pixels.
  final double iconSize;

  /// The group's name.
  final String title;

  /// The number of items in the group; null shows no count.
  final int? count;

  /// Creates a header for one group.
  const SectionHeaderRow( {
    super.key,
    required this.icon,
    required this.iconSize,
    required this.title,
    this.count,
  } );

  @override
  Widget build( BuildContext context ) {
    final text = Theme.of( context ).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB( 16, 16, 16, 4 ),
      child: Row(
        children: [
          Icon( icon, size: iconSize ),
          const SizedBox( width: 8 ),
          Text( title, style: text.titleSmall ),
          if ( count != null ) ...[
            const SizedBox( width: 6 ),
            Text( "($count)", style: text.bodySmall ),
          ],
        ],
      ),
    );
  }
}
