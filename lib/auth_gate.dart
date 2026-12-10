import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/pages/home_page.dart';
import 'package:exif_toolkit/pages/login_page.dart';
import 'package:exif_toolkit/pages/signup_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Shows the home page while a user is signed in and the login page
/// otherwise.
///
/// The session is restored automatically, so a user who signed in before is
/// taken straight to the home page instead of having to sign in again, and
/// signing out brings the login page back. The page that is shown is always
/// the same one, so the app never ends up with a login page on top of the
/// home page.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authStateChanges, this.authService});

  /// The stream of the signed in user. Only overridden in tests.
  final Stream<Object?>? authStateChanges;

  /// The service used to sign out. Only overridden in tests.
  final AuthService? authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<Object?> _stream = widget.authStateChanges ??
      FirebaseAuth.instance.authStateChanges();

  //Whether the sign up page is shown instead of the login page
  bool _showSignUp = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Object?>(
      stream: _stream,
      builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
        // Until the stream has reported the first time it is not known
        // whether a session has to be restored, so the gate waits instead of
        // showing the login page to a user who is already signed in.
        if (snapshot.connectionState == ConnectionState.none ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final Object? user = snapshot.data;
        if (user != null) {
          return HomePage(authService: widget.authService);
        }

        if (_showSignUp) {
          return SignupPage(
            authService: widget.authService,
            onSignIn: () => setState(() {
              _showSignUp = false;
            }),
          );
        }

        return LoginPage(
          authService: widget.authService,
          onSignUp: () => setState(() {
            _showSignUp = true;
          }),
        );
      },
    );
  }
}
