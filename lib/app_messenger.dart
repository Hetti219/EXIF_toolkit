import 'package:flutter/material.dart';

/// The messenger of the whole app.
///
/// The messenger belongs to the app and not to a single page, so a message
/// is still visible after the page that caused it has been replaced.
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Shows a message that is not tied to a single page.
///
/// The messenger belongs to the app and not to a page, so the message stays
/// visible even when the page that caused it has already been replaced.
void showAppMessage(String message, {SnackBarAction? action}) {
  appMessengerKey.currentState?.showSnackBar(
    SnackBar(content: Text(message), action: action),
  );
}
