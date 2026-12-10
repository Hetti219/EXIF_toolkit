import 'package:flutter/material.dart';

/// The messenger of the whole app.
///
/// A message that is shown after a sign in has to survive the page the user
/// was on: the session is restored as soon as Firebase reports the user, so
/// the login page is gone by the time the reason for a failed sign in is
/// known.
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
