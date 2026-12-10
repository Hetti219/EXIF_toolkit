import 'package:exif_toolkit/app_messenger.dart';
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

/// A service that records which authentication step was reached.
class _RecordingAuthService extends AuthService {
  final List<String> steps = <String>[];

  @override
  Future<void> authenticateWithBiometrics() async {
    steps.add('device');
    throw const AuthFailure(
      'authentication-failed',
      'Authentication was not completed.',
    );
  }

  @override
  Future<User> loginUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    steps.add('credentials');
    throw UnimplementedError();
  }

  @override
  Future<User> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    steps.add('credentials');
    throw UnimplementedError();
  }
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
        scaffoldMessengerKey: appMessengerKey,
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
        scaffoldMessengerKey: appMessengerKey,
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
        scaffoldMessengerKey: appMessengerKey,
        home: LoginPage(authService: _WorkingAuthService()),
      ),
    );

    await tester.enterText(find.byType(TextField).at(1), 'secret12');
    await tester.pumpAndSettle();

    expect(find.text('Password required'), findsNothing);
  });

  testWidgets('does not send the credentials when the device authentication '
      'fails', (WidgetTester tester) async {
    final _RecordingAuthService auth = _RecordingAuthService();
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: appMessengerKey,
        home: LoginPage(authService: auth),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret12');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(auth.steps, <String>['device']);
    expect(find.text('Authentication was not completed.'), findsOneWidget);
  });

  testWidgets('does not create an account when the device authentication '
      'fails', (WidgetTester tester) async {
    final _RecordingAuthService auth = _RecordingAuthService();
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: appMessengerKey,
        home: SignupPage(authService: auth),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'Secret12');
    await tester.enterText(find.byType(TextField).at(2), 'Secret12');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(auth.steps, <String>['device']);
  });
}
