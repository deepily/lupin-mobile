import 'package:flutter/material.dart';

import '../../../core/testing/test_keys.dart';
import '../../../shared/widgets/confirm_sheet.dart';

/// Asks "Podcast <name>?" in a bottom sheet inside the app, never a system dialog.
///
/// The Yes tap is the operator's go-ahead for the podcast, so nothing is sent before it.
///
/// Requires:
///   - [context] is mounted
///
/// Ensures:
///   - true only when the operator taps Yes
///   - false for No and for a dismissed sheet
Future<bool> showPodcastConfirmSheet( BuildContext context, String name ) {
  return showConfirmSheet(
    context,
    sheetKey: const Key( TestKeys.podcastConfirmSheet ),
    icon    : Icons.podcasts,
    title   : "Podcast $name?",
    subtitle: "The whole file is read out to a voice model.",
    noKey   : const Key( TestKeys.podcastConfirmNo ),
    noLabel : "No",
    yesKey  : const Key( TestKeys.podcastConfirmYes ),
    yesLabel: "Yes",
  );
}
