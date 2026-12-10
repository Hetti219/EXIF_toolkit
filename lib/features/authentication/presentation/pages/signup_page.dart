import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../shared/validators/input_validator.dart';
import '../bloc/auth_bloc.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: const SignupView(),
    );
  }
}

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordRetype = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _passwordRetypeError;

  @override
  void initState() {
    super.initState();
    _email.addListener(_validateEmail);
    _password.addListener(_validatePassword);
    _passwordRetype.addListener(_validateRetype);
  }

  @override
  void dispose() {
    super.dispose();
    _email.dispose();
    _password.dispose();
    _passwordRetype.dispose();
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

  void _validateRetype() {
    setState(() {
      _passwordRetypeError = RetypePasswordValidator.validate(
        _passwordRetype.text,
        _password.text,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Sign up', style: theme.textTheme.headlineMedium),
        centerTitle: true,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is SignUpSuccess) {
            context.read<AuthBloc>().add(const BiometricAuthRequested());
          } else if (state is BiometricAuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "User Sign up successful.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
            Navigator.pushReplacementNamed(context, '/login_page');
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Sign up failed. Error: ${state.message}",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          } else if (state is BiometricAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Biometric authentication failed: ${state.message}",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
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
                  const SizedBox(height: 10),
                  Image.asset(
                    'assets/images/app-logo.jpg',
                    width: 200,
                    height: 200,
                  ),
                  const SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        icon: const Icon(Icons.email_outlined),
                        labelText: 'Enter Email',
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
                    child: TextField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(
                        icon: const Icon(Icons.password_outlined),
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
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _passwordRetype,
                      obscureText: true,
                      decoration: InputDecoration(
                        icon: const Icon(Icons.password_outlined),
                        labelText: 'Retype Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFF1877F2)),
                        ),
                        errorText: _passwordRetypeError,
                      ),
                      cursorColor: const Color(0xFF1877F2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: state is AuthLoading
                        ? null
                        : () {
                            if (_emailError == null &&
                                _passwordError == null &&
                                _passwordRetypeError == null) {
                              context.read<AuthBloc>().add(
                                    SignUpRequested(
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
                            'Sign up',
                            style: theme.textTheme.labelLarge,
                          ),
                  ),
                  const SizedBox(height: 90),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login_page');
                    },
                    child: Text(
                      "Already have an Account? Log - In",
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