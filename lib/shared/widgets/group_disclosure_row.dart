/// The disclosure row at the head of a folding group.
library;

import 'package:flutter/material.dart';

/// A chevron, a one-line label and an optional trailing widget, as one tap target.
///
/// The Task List and the Holding Area both fold rows under a persona header.
/// Both need the same 48 dp target, chevron and spoken label.
/// The fixed sizes live here so a pane can indent its rows by [textInset].
///
/// The target's minimum height is `kMinInteractiveDimension` as a constraint and not tuned
/// padding. Below the floor a collapse aimed at one group lands on its neighbour, which
/// hides rows. The count belongs in [semanticLabel]: "collapsed" alone does not tell a
/// screen-reader user whether work is hidden or absent.
class GroupDisclosureRow extends StatelessWidget {
  /// The key on the tappable area.
  final Key toggleKey;

  /// What TalkBack reads; the visible text is excluded so it is not read twice.
  final String semanticLabel;

  /// True when the group's rows are shown.
  final bool expanded;

  /// Called when the row is tapped.
  final VoidCallback onToggle;

  /// The visible label, shown on one line with an ellipsis.
  final String label;

  /// Shown after the label, such as a count; null shows nothing.
  final Widget? trailing;

  /// Padding inside the 48 dp target; null adds none.
  final EdgeInsetsGeometry? padding;

  /// Creates a disclosure row.
  const GroupDisclosureRow( {
    super.key,
    required this.toggleKey,
    required this.semanticLabel,
    required this.expanded,
    required this.onToggle,
    required this.label,
    this.trailing,
    this.padding,
  } );

  /// The left gutter, in dp.
  static const double gutter      = 16;

  /// The chevron's size, in dp.
  static const double chevronSize = 20;

  /// The gap between chevron and label, in dp.
  static const double chevronGap  = 8;

  /// Where the label's text starts: gutter, chevron and gap together.
  ///
  /// It is derived from the three sizes above, so it moves with them.
  static const double textInset   = gutter + chevronSize + chevronGap;

  @override
  Widget build( BuildContext context ) {
    final row = Row(
      children : [
        Icon( expanded ? Icons.expand_more : Icons.chevron_right, size: chevronSize ),
        const SizedBox( width: chevronGap ),
        Expanded(
          child : Text(
            label,
            style    : Theme.of( context ).textTheme.titleSmall,
            maxLines : 1,
            overflow : TextOverflow.ellipsis,
          ),
        ),
        if ( trailing != null ) trailing!,
      ],
    );
    final inset = padding;

    return Semantics(
      button   : true,
      expanded : expanded,
      label    : semanticLabel,
      // The child's own text would otherwise be announced again after the label.
      child    : ExcludeSemantics(
        child : InkWell(
          key   : toggleKey,
          onTap : onToggle,
          child : ConstrainedBox(
            constraints : const BoxConstraints( minHeight: kMinInteractiveDimension ),
            child       : inset == null ? row : Padding( padding: inset, child: row ),
          ),
        ),
      ),
    );
  }
}
