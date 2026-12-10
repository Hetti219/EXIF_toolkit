import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../shared/validators/input_validator.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  String? _emailError;
  String? _passwordError;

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

  void _validateEmail() {
    setState(() {
      _emailError = EmailValidator.validate(_email.text);
    });
  }

  void _validatePassword() {
    setState(() {
      _passwordError = PasswordValidator.validate(_password.text);
    });
  }

  void _showResetDeviceDialog(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final ThemeData theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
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
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: () async {
                String email = emailController.text.trim();

                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                  Navigator.of(context).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Account Device Reset Email sent.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  );
                } on FirebaseException catch (e) {
                  if (e.code == 'user-not-found') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "User Email doesn't exist",
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Error sending Account Device Reset email: ${e.message}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    );
                  }
                }
              },
              child: Text(
                'Send Reset Link',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Login', style: theme.textTheme.headlineMedium),
        centerTitle: true,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            context.read<AuthBloc>().add(const BiometricAuthRequested());
          } else if (state is BiometricAuthSuccess) {
            log("User Logged Successfully!");
            Navigator.pushReplacementNamed(context, '/home_page');
          } else if (state is AuthError) {
            log("Login failed: ${state.message}");
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Login failed. Please check your credentials.'),
              ),
            );
          } else if (state is BiometricAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Biometric authentication failed: ${state.message}'),
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(height: 20),
                  Image.asset(
                    'assets/images/app-logo.jpg',
                    height: 200,
                    width: 200,
                  ),
                  const SizedBox(height: 50),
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
                          borderSide: const BorderSide(color: Color(0xFF1877F2)),
                        ),
                        errorText: _emailError,
                      ),
                      cursorColor: const Color(0xFF1877F2),
                    ),
                  ),
                  const SizedBox(height: 20),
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
                              borderSide: const BorderSide(color: Color(0xFF1877F2)),
                            ),
                            errorText: _passwordError,
                          ),
                          cursorColor: const Color(0xFF1877F2),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            _showResetDeviceDialog(context);
                          },
                          child: Text(
                            'Reset Account Device?',
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: state is AuthLoading
                        ? null
                        : () {
                            if (_emailError == null && _passwordError == null) {
                              context.read<AuthBloc>().add(
                                    SignInRequested(
                                      email: _email.text,
                                      password: _password.text,
                                    ),
                                  );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 20,
                      ),
                    ),
                    child: state is AuthLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Login',
                            style: theme.textTheme.labelLarge,
                          ),
                  ),
                  const SizedBox(height: 100),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/signup_page');
                    },
                    child: Text(
                      'Are you a new user? Sign up here',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}