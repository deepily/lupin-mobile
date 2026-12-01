/// A centred icon over a title, a detail and an optional action.
library;

import 'package:flutter/material.dart';

/// An icon over an optional title, detail and action, centred in its space.
///
/// It is the scaffold of an empty, unreachable or failed pane.
/// Callers pass the title, detail and action as widgets, so each keeps its own style and keys.
/// `ErrorRetryView` covers the common "message plus Retry" case with fixed styling.
class IconNotice extends StatelessWidget {
  /// The leading icon.
  final IconData icon;

  /// The icon's size in logical pixels.
  final double iconSize;

  /// The icon's colour; null takes the ambient icon colour.
  final Color? iconColor;

  /// The line under the icon, or null for none.
  final Widget? title;

  /// The text under the title, or null for none.
  final Widget? detail;

  /// The control at the bottom, such as a retry button, or null for none.
  final Widget? action;

  /// The space between the icon and what follows it.
  final double iconGap;

  /// The space between the title and the detail.
  final double detailGap;

  /// The space between the detail and the action.
  final double actionGap;

  /// Creates a notice.
  const IconNotice( {
    super.key,
    required this.icon,
    this.iconSize  = 40,
    this.iconColor,
    this.title,
    this.detail,
    this.action,
    this.iconGap   = 12,
    this.detailGap = 6,
    this.actionGap = 24,
  } );

  @override
  Widget build( BuildContext context ) {
    return Center(
      child : Padding(
        padding : const EdgeInsets.all( 24 ),
        child   : Column(
          mainAxisSize : MainAxisSize.min,
          children     : [
            Icon( icon, size: iconSize, color: iconColor ),
            if ( title != null || detail != null ) SizedBox( height: iconGap ),
            if ( title != null ) title!,
            if ( title != null && detail != null ) SizedBox( height: detailGap ),
            if ( detail != null ) detail!,
            if ( action != null ) ...[ SizedBox( height: actionGap ), action! ],
          ],
        ),
      ),
    );
  }
}
