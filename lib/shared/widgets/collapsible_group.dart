/// One expandable row standing in for a burst of same-progress-group items.
library;

import 'package:flutter/material.dart';

/// The latest item as the summary, a count chip, and a tap that expands the burst.
///
/// The expanded state is render-only. The toggle's test key is [togglePrefix] followed by
/// this widget's own key, so each caller keeps its own key family.
class CollapsibleGroup extends StatefulWidget {
  /// How many items the group stands for.
  final int count;

  /// What shows while the group is folded: the latest item.
  final Widget summary;

  /// Every item, shown in place of the summary while the group is open.
  final List<Widget> children;

  /// The test-key prefix of the toggle; the widget's own key is appended.
  final String togglePrefix;

  /// Starts open when something outside the group points at an item inside it.
  final bool initiallyExpanded;

  /// Space around each child while open; null adds none.
  final EdgeInsetsGeometry? childPadding;

  /// The count chip's label style; null takes the chip's default.
  final TextStyle? countStyle;

  /// Creates a collapsible group; [key] is required because it names the toggle.
  const CollapsibleGroup( {
    required Key key,
    required this.count,
    required this.summary,
    required this.children,
    required this.togglePrefix,
    this.initiallyExpanded = false,
    this.childPadding,
    this.countStyle,
  } ) : super( key: key );

  @override
  State<CollapsibleGroup> createState() => _CollapsibleGroupState();
}

class _CollapsibleGroupState extends State<CollapsibleGroup> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build( BuildContext context ) {
    final padding = widget.childPadding;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key   : Key( '${widget.togglePrefix}${widget.key.toString()}' ),
          onTap : () => setState( () => _expanded = !_expanded ),
          child : Row(
            children: [
              Expanded( child: _expanded ? const SizedBox.shrink() : widget.summary ),
              Padding(
                padding: const EdgeInsets.symmetric( horizontal: 8 ),
                child: Chip(
                  visualDensity : VisualDensity.compact,
                  avatar        : Icon( _expanded ? Icons.unfold_less : Icons.unfold_more, size: 14 ),
                  label         : Text( '×${widget.count}', style: widget.countStyle ),
                ),
              ),
            ],
          ),
        ),
        if ( _expanded )
          for ( final c in widget.children )
            if ( padding == null ) c else Padding( padding: padding, child: c ),
      ],
    );
  }
}
