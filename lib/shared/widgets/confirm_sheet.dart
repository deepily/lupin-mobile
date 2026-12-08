/// The two-button confirm sheet and confirm dialog shared across the app.
library;

import 'package:flutter/material.dart';

/// Asks a yes or no question in a bottom sheet inside the app, never a system dialog.
///
/// Requires:
///   - [context] is mounted
///
/// Ensures:
///   - true only when the confirm button is tapped
///   - false for the decline button and for a dismissed sheet
Future<bool> showConfirmSheet(
  BuildContext context, {
  required Key      sheetKey,
  required IconData icon,
  required String   title,
  required String   subtitle,
  required Key      noKey,
  required String   noLabel,
  required Key      yesKey,
  required String   yesLabel,
} ) async {
  final yes = await showModalBottomSheet<bool>(
    context: context,
    builder: ( sheetContext ) => SafeArea(
      child: Column(
        key         : sheetKey,
        mainAxisSize: MainAxisSize.min,
        children    : [
          ListTile(
            leading : Icon( icon ),
            title   : Text( title ),
            subtitle: Text( subtitle ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB( 16, 0, 16, 12 ),
            // Wraps the buttons onto a second line instead of overflowing when a long
            // label meets a narrow phone or a large text scale.
            child: OverflowBar(
              alignment        : MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing          : 8,
              overflowSpacing  : 8,
              children: [
                TextButton(
                  key      : noKey,
                  onPressed: () => Navigator.of( sheetContext ).pop( false ),
                  child    : Text( noLabel ),
                ),
                FilledButton(
                  key      : yesKey,
                  onPressed: () => Navigator.of( sheetContext ).pop( true ),
                  child    : Text( yesLabel ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  return yes == true;
}

/// Asks a yes or no question in a centred dialog with a Cancel-style and a confirm button.
///
/// Requires:
///   - [context] is mounted
///
/// Ensures:
///   - true only when the confirm button is tapped
///   - false for the decline button and for a dismissed dialog
Future<bool> showConfirmDialog(
  BuildContext context, {
  Key?            dialogKey,
  required Widget title,
  required Widget content,
  Key?            noKey,
  required String noLabel,
  Key?            yesKey,
  required String yesLabel,
} ) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: ( dialogContext ) => AlertDialog(
      key     : dialogKey,
      title   : title,
      content : content,
      actions : [
        TextButton(
          key       : noKey,
          onPressed : () => Navigator.of( dialogContext ).pop( false ),
          child     : Text( noLabel ),
        ),
        FilledButton(
          key       : yesKey,
          onPressed : () => Navigator.of( dialogContext ).pop( true ),
          child     : Text( yesLabel ),
        ),
      ],
    ),
  );
  return yes == true;
}
