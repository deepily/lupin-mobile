import 'package:flutter/material.dart';

import '../../../core/testing/test_keys.dart';
import '../../../shared/widgets/group_disclosure_row.dart';

/// One owner group's header, the pane's second disclosure surface.
///
/// The row's ellipsis hides verbs and this hides rows, so it is not the row's disclosure
/// reused. The count is in the label. "Collapsed" alone does not tell a screen-reader user
/// whether work is hidden or absent, since a collapsed group and an empty one would
/// announce identically. `Semantics( button:, expanded:, label: )` is the phone-meaningful
/// form of a keyboard-operable header, and it is testable.
class TaskGroupHeader extends StatelessWidget {
  /// The owner label, or "Unassigned".
  final String ownerLabel;

  /// How many rows the group holds.
  final int count;

  /// True when the group's rows are shown.
  final bool expanded;

  /// Called when the header is tapped.
  final VoidCallback onToggle;

  /// Creates the header.
  const TaskGroupHeader( {
    super.key,
    required this.ownerLabel,
    required this.count,
    required this.expanded,
    required this.onToggle,
  } );

  /// Where the label's text starts; the pane indents its rows by this.
  static const double textInset = GroupDisclosureRow.textInset;

  /// What TalkBack reads, as a static so the test asserts the string the widget renders.
  static String semanticLabel( String ownerLabel, int count ) =>
      '$ownerLabel, $count ${count == 1 ? 'task' : 'tasks'}';

  @override
  Widget build( BuildContext context ) {
    return GroupDisclosureRow(
      toggleKey     : Key( '${TestKeys.taskListGroupHeaderPrefix}$ownerLabel' ),
      semanticLabel : semanticLabel( ownerLabel, count ),
      expanded      : expanded,
      onToggle      : onToggle,
      label         : ownerLabel,
      trailing      : Text( '$count' ),
      padding       : const EdgeInsets.symmetric(
        vertical   : 12,
        horizontal : GroupDisclosureRow.gutter,
      ),
    );
  }
}
