import 'dart:async';

import 'package:exif_toolkit/app_messenger.dart';
import 'package:exif_toolkit/auth_gate.dart';
import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/pages/home_page.dart';
import 'package:exif_toolkit/pages/login_page.dart';
import 'package:exif_toolkit/pages/signup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A service that ends the session of the fake user.
class _FakeAuthService extends AuthService {
  _FakeAuthService(this.onSignOut);

  final Future<void> Function() onSignOut;

  @override
  Future<void> signOut() async {
    await onSignOut();
  }
}

void main() {
  late StreamController<Object?> session;

  setUp(() {
    session = StreamController<Object?>();
  });

  tearDown(() async {
    await session.close();
  });

  Future<void> pumpGate(
    WidgetTester tester, {
    AuthService? authService,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: appMessengerKey,
        home: AuthGate(
          authStateChanges: session.stream,
          authService: authService,
        ),
      ),
    );
  }

  testWidgets('waits for the session before it shows a page',
      (WidgetTester tester) async {
    await pumpGate(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('shows the login page when nobody is signed in',
      (WidgetTester tester) async {
    await pumpGate(tester);
    session.add(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('restores the session of a user who is signed in',
      (WidgetTester tester) async {
    await pumpGate(tester);
    session.add(Object());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('signing out brings the login page back',
      (WidgetTester tester) async {
    await pumpGate(
      tester,
      authService: _FakeAuthService(() async {
        session.add(null);
      }),
    );
    session.add(Object());
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('shows the sign up page instead of a second login page',
      (WidgetTester tester) async {
    await pumpGate(tester);
    session.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.ensureVisible(
      find.text('Are you a new user? Sign up here'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Are you a new user? Sign up here'));
    await tester.pumpAndSettle();

    expect(find.byType(SignupPage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('shows the login page again after the sign up page was closed',
      (WidgetTester tester) async {
    await pumpGate(tester);
    session.add(null);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.text('Are you a new user? Sign up here'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Are you a new user? Sign up here'));
    await tester.pumpAndSettle();
    expect(find.byType(SignupPage), findsOneWidget);

    await tester.ensureVisible(find.text('Already have an Account? Log - In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Already have an Account? Log - In'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(SignupPage), findsNothing);
  });
}
