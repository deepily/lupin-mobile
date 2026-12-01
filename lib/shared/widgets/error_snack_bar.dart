/// The red failure snackbar that the artifact and document viewers show.
library;

import 'package:flutter/material.dart';

/// Shows [message] in a red snackbar on [context]'s messenger.
///
/// Requires:
///   - [context] is mounted; callers check `mounted` after any await
void showErrorSnackBar( BuildContext context, String message ) {
  ScaffoldMessenger.of( context ).showSnackBar(
    SnackBar( content: Text( message ), backgroundColor: Colors.red ),
  );
}
