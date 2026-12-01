/// The two-button confirm sheet shared by the podcast prompts.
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key      : noKey,
                  onPressed: () => Navigator.of( sheetContext ).pop( false ),
                  child    : Text( noLabel ),
                ),
                const SizedBox( width: 8 ),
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
