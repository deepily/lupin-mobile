/// The tappable card that opens a screen, shared by the home and agentic lists.
library;

import 'package:flutter/material.dart';

/// A card with an icon, a title, a subtitle and a chevron.
class NavCard extends StatelessWidget {
  /// The leading icon.
  final IconData icon;

  /// The destination's name.
  final String title;

  /// One line saying what is there.
  final String subtitle;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  /// Space around the card; null keeps the theme's card margin.
  final EdgeInsetsGeometry? margin;

  /// Creates a navigation card.
  const NavCard( {
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.margin,
  } );

  @override
  Widget build( BuildContext context ) {
    return Card(
      margin: margin,
      child: ListTile(
        leading  : Icon( icon, size: 32 ),
        title    : Text( title ),
        subtitle : Text( subtitle ),
        trailing : const Icon( Icons.chevron_right ),
        onTap    : onTap,
      ),
    );
  }
}
