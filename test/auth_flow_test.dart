import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/pages/login_page.dart';
import 'package:exif_toolkit/pages/signup_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// A service that always refuses the sign in with a known reason.
class _FailingAuthService extends AuthService {
  _FailingAuthService(this.failure);

  final AuthFailure failure;

  @override
  Future<User> loginUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    throw failure;
  }

  @override
  Future<User> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    throw failure;
  }

  @override
  Future<void> authenticateWithBiometrics() async {}
}

class _WorkingAuthService extends AuthService {
  @override
  Future<User> loginUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<void> authenticateWithBiometrics() async {}
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows the reason when the sign in fails',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authService: _FailingAuthService(
            const AuthFailure(
              'wrong-password',
              'That email or password is incorrect.',
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret12');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('That email or password is incorrect.'),
      findsOneWidget,
    );
  });

  testWidgets('shows the reason when the sign up fails',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SignupPage(
          authService: _FailingAuthService(
            const AuthFailure(
              'email-already-in-use',
              'An account already exists for that email.',
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'Secret12');
    await tester.enterText(find.byType(TextField).at(2), 'Secret12');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(
      find.text('An account already exists for that email.'),
      findsOneWidget,
    );
  });

  testWidgets('does not show an error for a valid password',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(authService: _WorkingAuthService()),
      ),
    );

    await tester.enterText(find.byType(TextField).at(1), 'secret12');
    await tester.pumpAndSettle();

    expect(find.text('Password required'), findsNothing);
  });
}
