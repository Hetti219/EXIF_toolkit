import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/authentication/input_validator.dart';
import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.authService});

  /// The service used to create an account. Only overridden in tests.
  final AuthService? authService;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late final AuthService _auth = widget.authService ?? AuthService();

  //Controllers
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordRetype = TextEditingController();

  //Error message variables
  String? _emailError;
  String? _passwordError;
  String? _passwordRetypeError;

  //Whether the sign up attempt is running
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _email.addListener(_validateEmail);

    _password.addListener(_validatePassword);
    //The confirmation has to be checked again when the password changes.
    _password.addListener(_validateRetype);
    _passwordRetype.addListener(_validateRetype);
  }

  @override
  void dispose() {
    super.dispose();
    _email.dispose();
    _password.dispose();
    _passwordRetype.dispose();
  }

  //Email validation
  void _validateEmail() {
    setState(() {
      _emailError = EmailValidator.validate(_email.text);
    });
  }

  //Password validation
  void _validatePassword() {
    setState(() {
      _passwordError = PasswordValidator.validate(_password.text);
    });
  }

  //Password retype validation
  void _validateRetype() {
    setState(() {
      _passwordRetypeError = RetypePasswordValidator.validate(
          _passwordRetype.text, _password.text);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Sign up', style: theme.textTheme.headlineMedium),
        centerTitle: true,
        //backgroundColor: theme.colorScheme.primary,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const SizedBox(
                height: 10,
              ),
              Image.asset(
                'assets/images/app-logo.jpg',
                width: 200,
                height: 200,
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
                      icon: const Icon(Icons.email_outlined),
                      labelText: 'Enter Email',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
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
                child: TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                      icon: const Icon(Icons.password_outlined),
                      labelText: 'Enter Password',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide:
                              const BorderSide(color: Color(0xFF1877F2))),
                      errorText: _passwordError),
                  cursorColor: const Color(0xFF1877F2),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _passwordRetype,
                  obscureText: true,
                  decoration: InputDecoration(
                      icon: const Icon(Icons.password_outlined),
                      labelText: 'Confirm Password',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide:
                              const BorderSide(color: Color(0xFF1877F2))),
                      errorText: _passwordRetypeError),
                  cursorColor: const Color(0xFF1877F2),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _signup,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 20)),
                child: Text(
                  _isSubmitting ? 'Creating account...' : 'Sign up',
                  style: theme.textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 90),
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/login_page');
                },
                child: Text("Already have an Account? Log - In",
                    style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signup() async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await _auth.createUserWithEmailAndPassword(
        _email.text.trim(),
        _password.text,
      );
      await _auth.authenticateWithBiometrics();
      if (!mounted) {
        return;
      }
      _showMessage('User Sign up successful.');
      Navigator.pushReplacementNamed(context, '/login_page');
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
