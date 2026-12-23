import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/data/local_storage_service.dart';
import 'package:trackiva/state/trackiva_controller.dart';

Future<TrackivaController> _pumpLogin(WidgetTester tester) async {
  final controller = TrackivaController();
  await controller.initialize();
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _submitLogin(
  WidgetTester tester, {
  String email = 'tester@example.com',
  String password = 'secret123',
  bool rememberMe = false,
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  if (rememberMe) {
    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
  }
  final signIn = find.widgetWithText(FilledButton, 'Sign In');
  await tester.ensureVisible(signIn);
  await tester.pumpAndSettle();
  await tester.tap(signIn);
  await tester.pumpAndSettle();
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

    final signIn = find.widgetWithText(FilledButton, 'Sign In');
    await tester.ensureVisible(signIn);
    await tester.pumpAndSettle();
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(signIn);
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

  testWidgets('Forgot password link shows an offline help dialog', (
    tester,
  ) async {
    await _pumpLogin(tester);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Got it'), findsOneWidget);
    expect(find.textContaining('local mock sign-in'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Got it'), findsNothing);
  });

  testWidgets('Valid mock sign-in navigates to the 4-tab home screen', (
    tester,
  ) async {
    final controller = await _pumpLogin(tester);

    await _submitLogin(tester);

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  test(
    'Remember me persists the session locally until sign out',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final first = TrackivaController(storage: storage);
      await first.initialize();
      await first.signIn(email: 'offline@trackiva.app', rememberMe: true);

      final reloadStorage = await LocalStorageService.create();
      final second = TrackivaController(storage: reloadStorage);
      await second.initialize();
      expect(second.isSignedIn, isTrue);
      expect(second.userEmail, 'offline@trackiva.app');
      expect(second.rememberMe, isTrue);

      await second.signOut();
      final afterSignOut = TrackivaController(storage: reloadStorage);
      await afterSignOut.initialize();
      expect(afterSignOut.isSignedIn, isFalse);
    },
  );

  testWidgets('Sign Out from the Summary menu returns to the login screen', (
    tester,
  ) async {
    final controller = TrackivaController();
    await controller.initialize();
    await controller.signIn(email: 'tester@example.com');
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

    expect(controller.isSignedIn, isFalse);
    expect(find.text('Sign in to continue'), findsOneWidget);
  });
}
