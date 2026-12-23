import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/services/auth_service.dart';
import 'package:trackiva/state/trackiva_controller.dart';

import 'support/fake_auth_service.dart';
import 'support/test_controller.dart';

Future<TrackivaController> _pumpLogin(
  WidgetTester tester, {
  FakeAuthService? authService,
}) async {
  final controller = TrackivaController(
    authService: authService ?? FakeAuthService(),
  );
  await controller.initialize();
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _enterSignIn(
  WidgetTester tester, {
  String email = 'tester@example.com',
  String password = 'secret123',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
}

Future<void> _enterSignUp(
  WidgetTester tester, {
  String username = 'tester',
  String email = 'tester@example.com',
  String password = 'secret123',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), username);
  await tester.enterText(find.byType(TextFormField).at(1), email);
  await tester.enterText(find.byType(TextFormField).at(2), password);
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App opens on the login screen and validates the form', (
    tester,
  ) async {
    final controller = await _pumpLogin(tester);

    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(controller.isSignedIn, isFalse);

    await _tapButton(tester, 'Sign In');
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await _enterSignIn(tester, email: 'not-an-email', password: '123');
    await _tapButton(tester, 'Sign In');
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(controller.isSignedIn, isFalse);
  });

  testWidgets('Password visibility toggle switches obscure text', (
    tester,
  ) async {
    await _pumpLogin(tester);

    EditableText passwordField() => tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(passwordField().obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(passwordField().obscureText, isTrue);
  });

  testWidgets('Forgot password sends a reset email through the backend', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await _pumpLogin(tester, authService: auth);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid email address to reset your password.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tester@example.com',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset password?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Send Link'));
    await tester.pumpAndSettle();

    expect(auth.resetPasswordCalls, 1);
    expect(auth.lastEmail, 'tester@example.com');
    expect(
      find.text('Password reset link sent to tester@example.com.'),
      findsOneWidget,
    );
  });

  testWidgets('Valid sign-in navigates to the 4-tab home screen', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final controller = await _pumpLogin(tester, authService: auth);

    await _enterSignIn(
      tester,
      email: 'tester@example.com',
      password: 'secret123',
    );
    await _tapButton(tester, 'Sign In');
    await tester.pumpAndSettle();

    expect(auth.signInCalls, 1);
    expect(auth.lastEmail, 'tester@example.com');
    expect(auth.lastPassword, 'secret123');
    expect(controller.isSignedIn, isTrue);
    expect(controller.userEmail, 'tester@example.com');
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('Shows a loading indicator while sign-in is in flight', (
    tester,
  ) async {
    final auth = FakeAuthService()..signInGate = Completer<void>();
    await _pumpLogin(tester, authService: auth);

    await _enterSignIn(tester);
    await _tapButton(tester, 'Sign In');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Signing In...'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Signing In...'),
    );
    expect(button.onPressed, isNull);

    auth.signInGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
  });

  testWidgets('Displays backend sign-in errors in the UI', (tester) async {
    final auth = FakeAuthService()
      ..signInError = const AuthFailure(
        'Incorrect email or password. Please try again.',
        code: AuthFailureCode.invalidCredentials,
      );
    final controller = await _pumpLogin(tester, authService: auth);

    await _enterSignIn(tester);
    await _tapButton(tester, 'Sign In');
    await tester.pumpAndSettle();

    expect(
      find.text('Incorrect email or password. Please try again.'),
      findsOneWidget,
    );
    expect(controller.isSignedIn, isFalse);
    expect(find.text('Sign in to continue'), findsOneWidget);
  });

  testWidgets('Sign Up validates fields and creates an account', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final controller = await _pumpLogin(tester, authService: auth);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));

    await _tapButton(tester, 'Create Account');
    await tester.pumpAndSettle();
    expect(find.text('Please enter a username'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await _enterSignUp(
      tester,
      username: 'ab',
      email: 'tester@example.com',
      password: '123',
    );
    await _tapButton(tester, 'Create Account');
    await tester.pumpAndSettle();
    expect(find.text('Username must be at least 3 characters'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    await _enterSignUp(tester);
    await _tapButton(tester, 'Create Account');
    await tester.pumpAndSettle();

    expect(auth.signUpCalls, 1);
    expect(auth.lastUsername, 'tester');
    expect(auth.lastEmail, 'tester@example.com');
    expect(controller.isSignedIn, isTrue);
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
  });

  testWidgets('Sign Up without a session asks the user to confirm email', (
    tester,
  ) async {
    final auth = FakeAuthService()..signUpCreatesSession = false;
    final controller = await _pumpLogin(tester, authService: auth);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    await _enterSignUp(tester);
    await _tapButton(tester, 'Create Account');
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isFalse);
    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(
      find.text('Account created. Check your email to confirm, then sign in.'),
      findsOneWidget,
    );
  });

  testWidgets('A persisted session opens straight to the home screen', (
    tester,
  ) async {
    final auth = FakeAuthService(
      initialUser: const AuthUser(
        id: 'user-1',
        email: 'persisted@example.com',
        username: 'persisted',
      ),
    );
    final controller = await _pumpLogin(tester, authService: auth);

    expect(controller.isSignedIn, isTrue);
    expect(controller.userEmail, 'persisted@example.com');
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('Sign Out from the Summary menu returns to the login screen', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final controller = await createSignedInController(authService: auth);
    await tester.pumpWidget(TrackivaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign Out'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(controller.isSignedIn, isFalse);
    expect(find.text('Sign in to continue'), findsOneWidget);
  });
}
