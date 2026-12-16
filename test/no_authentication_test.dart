import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The words that would mean that the app asks for an account again.
const List<String> _authenticationWords = <String>[
  'firebase_auth',
  'firebase_core',
  'local_auth',
  'AuthGate',
  'AuthService',
  'signInWith',
  'signOut',
  'biometric',
  'Biometric',
];

void main() {
  test('the app has no account and asks for no sign in', () {
    // The app edits the photos of the device, it needs no account and no
    // server, so nothing of the authentication may creep back into it.
    final List<File> sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart'))
        .toList();

    final List<String> offenders = <String>[];
    for (final File file in sources) {
      final String source = file.readAsStringSync();
      for (final String word in _authenticationWords) {
        if (source.contains(word)) {
          offenders.add('${file.path}: $word');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'The app has no account, so the authentication may not creep '
          'back into it.',
    );
  });

  test('the dependencies of the authentication are gone', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec.contains('firebase_auth'), isFalse);
    expect(pubspec.contains('firebase_core'), isFalse);
    expect(pubspec.contains('local_auth'), isFalse);
  });

  test('the app does not ask for the biometric permission', () {
    final String manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(manifest.contains('USE_BIOMETRIC'), isFalse);
  });
}
