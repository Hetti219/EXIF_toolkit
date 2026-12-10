import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// A failed authentication step.
///
/// The [message] is written for the user and can be shown as is, while the
/// [code] stays stable enough to be logged or handled in a test.
class AuthFailure implements Exception {
  const AuthFailure(this.code, this.message);

  /// A stable code, for example `wrong-password`.
  final String code;

  /// The message shown to the user.
  final String message;

  @override
  String toString() => 'AuthFailure($code): $message';
}

/// Turns a Firebase error code into a message the user can act on.
///
/// The codes for an unknown account and a wrong password deliberately share
/// the same message so that the app does not reveal which email addresses have
/// an account.
String messageForFirebaseCode(String code) {
  switch (code) {
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'user-mismatch':
      return 'That email or password is incorrect.';
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'weak-password':
      return 'Choose a stronger password.';
    case 'too-many-requests':
      return 'Too many attempts. Try again later.';
    case 'network-request-failed':
      return 'Network error. Check your connection and try again.';
    case 'operation-not-allowed':
    case 'admin-restricted-operation':
      return 'Signing in is not available for this build.';
    default:
      return 'Something went wrong. Please try again.';
  }
}

/// Turns a `local_auth` error code into a message the user can act on.
String messageForLocalAuthCode(String code) {
  switch (code) {
    case 'PasscodeNotSet':
      return 'Set up a screen lock on this device to protect the app.';
    case 'NotEnrolled':
      return 'No biometrics are enrolled on this device. Use your screen lock '
          'or add a fingerprint in the system settings.';
    case 'NotAvailable':
      return 'This device does not support biometric authentication. Use your '
          'screen lock instead.';
    case 'OtherOperatingSystem':
      return 'Biometric authentication is not supported on this device.';
    case 'LockedOut':
      return 'Too many attempts. Try again in a moment.';
    case 'PermanentlyLockedOut':
      return 'Biometric authentication is locked. Unlock the device with your '
          'PIN, pattern or password first.';
    default:
      return 'Authentication could not be completed.';
  }
}

/// Signs users in and out and runs the device authentication.
class AuthService {
  //The instances are created on demand so that the service can be constructed
  //in a test without an initialised Firebase app.
  FirebaseAuth get _auth => FirebaseAuth.instance;
  LocalAuthentication get _bio => LocalAuthentication();

  /// Creates an account.
  ///
  /// Throws an [AuthFailure] with a message that can be shown to the user.
  Future<User> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user == null) {
        throw const AuthFailure('unknown', 'Sign up failed. Please try again.');
      }
      return user;
    } on FirebaseAuthException catch (error) {
      debugPrint('Sign up failed: ${error.code}');
      throw AuthFailure(error.code, messageForFirebaseCode(error.code));
    } on AuthFailure {
      rethrow;
    } catch (error) {
      debugPrint('Sign up failed: $error');
      throw const AuthFailure('unknown', 'Sign up failed. Please try again.');
    }
  }

  /// Signs a user in.
  ///
  /// Throws an [AuthFailure] with a message that can be shown to the user.
  Future<User> loginUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential credential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user == null) {
        throw const AuthFailure(
          'unknown',
          'Sign in failed. Please try again.',
        );
      }
      return user;
    } on FirebaseAuthException catch (error) {
      debugPrint('Sign in failed: ${error.code}');
      throw AuthFailure(error.code, messageForFirebaseCode(error.code));
    } on AuthFailure {
      rethrow;
    } catch (error) {
      debugPrint('Sign in failed: $error');
      throw const AuthFailure('unknown', 'Sign in failed. Please try again.');
    }
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      debugPrint('Sign out failed: $error');
      throw const AuthFailure(
        'sign-out-failed',
        'Could not sign you out. Please try again.',
      );
    }
  }

  /// Asks the user to prove who they are.
  ///
  /// Biometrics are used when they are available, but the device PIN, pattern
  /// or password is accepted as a fallback. A device without a fingerprint
  /// reader is therefore not locked out of the app.
  ///
  /// Throws an [AuthFailure] when the user could not be authenticated.
  Future<void> authenticateWithBiometrics() async {
    try {
      final bool canCheckBiometrics = await _bio.canCheckBiometrics;
      final bool isDeviceSupported = await _bio.isDeviceSupported();
      if (!canCheckBiometrics && !isDeviceSupported) {
        debugPrint('No biometric hardware is available on this device.');
      }

      final bool authenticated = await _bio.authenticate(
        localizedReason: 'Please authenticate to proceed',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
          sensitiveTransaction: true,
        ),
      );
      if (!authenticated) {
        throw const AuthFailure(
          'authentication-failed',
          'Authentication was not completed.',
        );
      }
    } on PlatformException catch (error) {
      debugPrint('Device authentication failed: ${error.code}');
      throw AuthFailure(
        error.code,
        messageForLocalAuthCode(error.code),
      );
    } on AuthFailure {
      rethrow;
    } catch (error) {
      debugPrint('Device authentication failed: $error');
      throw const AuthFailure(
        'authentication-failed',
        'Authentication could not be completed.',
      );
    }
  }
}
