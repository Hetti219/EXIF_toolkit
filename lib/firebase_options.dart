import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration for the app.
///
/// The values are injected at build time instead of being committed:
///
/// ```sh
/// flutter build apk --release \
///   --dart-define=FIREBASE_API_KEY=... \
///   --dart-define=FIREBASE_APP_ID=... \
///   --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
///   --dart-define=FIREBASE_PROJECT_ID=... \
///   --dart-define=FIREBASE_AUTH_DOMAIN=... \
///   --dart-define=FIREBASE_STORAGE_BUCKET=...
/// ```
///
/// When no value is given the app falls back to the configuration the native
/// side provides, which is the `google-services.json` file handled by the
/// Google Services Gradle plugin. That keeps the existing release build
/// working while allowing a checkout without any Firebase file to be built.
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  /// The Web API key of the Firebase project.
  static const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');

  /// The Firebase app id.
  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');

  /// The messaging sender id of the Firebase project.
  static const String messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

  /// The Firebase project id.
  static const String projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  /// The authentication domain of the Firebase project.
  static const String authDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  /// The storage bucket of the Firebase project.
  static const String storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  /// Whether enough configuration was provided to talk to Firebase directly.
  static bool get isConfigured =>
      apiKey.isNotEmpty && appId.isNotEmpty && projectId.isNotEmpty;

  /// The options for the current platform.
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: authDomain,
      storageBucket: storageBucket,
    );
  }
}
