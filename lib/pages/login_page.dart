import 'package:exif_toolkit/app_messenger.dart';
import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/authentication/input_validator.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.authService, this.onSignUp});

  /// The service used to sign a user in. Only overridden in tests.
  final AuthService? authService;

  /// Called when the user asks for the sign up page.
  ///
  /// The auth gate uses it to show the sign up page itself, so that the app
  /// only ever has one login page. Without it the page is pushed as a route.
  final VoidCallback? onSignUp;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthService _auth = widget.authService ?? AuthService();

  //Controllers
  final _email = TextEditingController();
  final _password = TextEditingController();

  //Error message variables
  String? _emailError;
  String? _passwordError;

  //Whether a sign in attempt is running
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _email.addListener(_validateEmail);

    _password.addListener(_validatePassword);
  }

  @override
  void dispose() {
    super.dispose();
    _email.dispose();
    _password.dispose();
  }

  //Email validation
  void _validateEmail() {
    setState(() {
      _emailError = EmailValidator.validate(_email.text);
    });
  }

  //Password validation
  //
  //Only the presence of a password is checked here. The strength rules are
  //applied when an account is created, not when an existing account is used,
  //so a valid password is never rejected on this screen.
  void _validatePassword() {
    setState(() {
      _passwordError =
          _password.text.isEmpty ? 'Password required' : null;
    });
  }

  void _showMessage(String message) {
    //The message is shown by the messenger of the app, so that it is still
    //visible after the login page has been replaced by the home page.
    showAppMessage(message);
  }

  Future<void> _showResetDeviceDialog(BuildContext context) async {
    final TextEditingController emailController = TextEditingController();
    final ThemeData theme = Theme.of(context);
    //The messenger is taken from the page so that it can be used after the
    //dialog has been closed.
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(
              'Reset Account Device',
              style: theme.textTheme.headlineMedium,
            ),
            content: TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: theme.textTheme.labelMedium,
              decoration: const InputDecoration(labelText: 'Enter Email'),
            ),
            actions: <Widget>[
              TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: theme.textTheme.bodyMedium,
                  )),
              TextButton(
                  onPressed: () async {
                    final String email = emailController.text.trim();
                    final String? validationError =
                        EmailValidator.validate(email);
                    if (validationError != null) {
                      messenger.showSnackBar(SnackBar(
                        content: Text(
                          validationError,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ));
                      return;
                    }
                    try {
                      await FirebaseAuth.instance
                          .sendPasswordResetEmail(email: email);
                      if (!dialogContext.mounted) {
                        return;
                      }
                      Navigator.of(dialogContext).pop();
                      //The same message is shown for every address so that the
                      //app does not reveal which ones have an account.
                      messenger.showSnackBar(SnackBar(
                        content: Text(
                          'If that address has an account, a reset link is on '
                          'its way.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ));
                    } on FirebaseException catch (error) {
                      messenger.showSnackBar(SnackBar(
                        content: Text(
                          'Could not send the reset email. Please try again '
                          'later.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ));
                      debugPrint('Password reset failed: ${error.code}');
                    }
                  },
                  child: Text(
                    'Send Reset Link',
                    style: theme.textTheme.bodyMedium,
                  ))
            ],
          );
        },
      );
    } finally {
      emailController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
        appBar: AppBar(
          title: Text('Login', style: theme.textTheme.headlineMedium),
          centerTitle: true,
          //backgroundColor: theme.colorScheme.inversePrimary,
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 20,
                ),
                Image.asset(
                  'assets/images/app-logo.jpg',
                  height: 200,
                  width: 200,
                ),
                const SizedBox(
                  height: 50,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                        icon: const Icon(Icons.email),
                        labelText: 'Enter User Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide:
                                const BorderSide(color: Color(0xFF1877F2))),
                        errorText: _emailError),
                    cursorColor: const Color(0xFF1877F2),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TextField(
                          controller: _password,
                          obscureText: true,
                          decoration: InputDecoration(
                              icon: const Icon(Icons.password),
                              labelText: 'Enter Password',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                      color: Color(0xFF1877F2))),
                              errorText: _passwordError),
                          cursorColor: const Color(0xFF1877F2),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        GestureDetector(
                          onTap: () {
                            _showResetDeviceDialog(context);
                          },
                          child: Text(
                            'Reset Account Device?',
                            style: theme.textTheme.labelSmall,
                          ),
                        )
                      ]),
                ),
                const SizedBox(
                  height: 20,
                ),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _login,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 20)),
                  child: Text(
                    _isSubmitting ? 'Signing in...' : 'Login',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(
                  height: 100,
                ),
                GestureDetector(
                  onTap: () {
                    if (widget.onSignUp != null) {
                      widget.onSignUp!();
                    } else {
                      Navigator.pushReplacementNamed(context, '/signup_page');
                    }
                  },
                  child: Text(
                    'Are you a new user? Sign up here',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              ],
            ),
          ),
        ));
  }

  Future<void> _login() async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      //The device authentication comes first: the app only lets a person in
      //who can prove it on the device. The session is restored by the auth
      //gate as soon as Firebase reports the user, so nothing has to be
      //navigated here.
      await _auth.authenticateWithBiometrics();
      await _auth.loginUserWithEmailAndPassword(
        _email.text.trim(),
        _password.text,
      );
      _showMessage('Signed in successfully.');
      if (!mounted) {
        return;
      }
      if (widget.onSignUp == null) {
        //The page was opened as a route instead of by the auth gate, so the
        //gate underneath has to show the home page again.
        Navigator.of(context)
            .popUntil((Route<dynamic> route) => route.isFirst);
      }
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      _showMessage(failure.message);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
