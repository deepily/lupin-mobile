import 'package:flutter/material.dart';

import '../../core/testing/test_keys.dart';
import '../../shared/widgets/confirm_sheet.dart';

/// Asks "Download over mobile data?" in a bottom sheet inside the app, never a system dialog.
///
/// Requires:
///   - [context] is mounted
///
/// Ensures:
///   - true only when the listener taps Download
///   - false for Cancel and for a dismissed sheet
Future<bool> showPodcastDataSheet( BuildContext context, String title ) {
  return showConfirmSheet(
    context,
    sheetKey: const Key( TestKeys.podcastDataSheet ),
    icon    : Icons.signal_cellular_alt,
    title   : "Download over mobile data?",
    subtitle: "$title is not on this phone yet. Wi-Fi would download it for free.",
    noKey   : const Key( TestKeys.podcastDataNo ),
    noLabel : "Cancel",
    yesKey  : const Key( TestKeys.podcastDataYes ),
    yesLabel: "Download",
  );
}
