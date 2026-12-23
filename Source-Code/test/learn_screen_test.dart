import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/state/trackiva_controller.dart';

Future<TrackivaController> _openLearnTab(WidgetTester tester) async {
  final controller = TrackivaController();
  await controller.initialize();
  await controller.signIn(email: 'tester@example.com');
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Learn'));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('Learn hub shows header, filters, and all four sections', (
    tester,
  ) async {
    await _openLearnTab(tester);

    expect(find.text('Learn Hub'), findsOneWidget);
    expect(find.text('Structured Awareness Resource'), findsOneWidget);
    expect(find.text('Definitions (5)'), findsOneWidget);
    expect(find.text('Rights (5)'), findsOneWidget);
    expect(find.text('Responsibilities (5)'), findsOneWidget);
    expect(find.text('Guidance (5)'), findsOneWidget);
    expect(find.text('Awareness Tracker'), findsOneWidget);
    expect(find.text('Right to Clear Information'), findsOneWidget);
  });

  testWidgets('Learn hub search filters resources by keyword', (tester) async {
    await _openLearnTab(tester);

    await tester.enterText(find.byType(TextField), 'privacy');
    await tester.pumpAndSettle();

    expect(find.text('Right to Access Your Records'), findsNothing);
    expect(find.text('Avoid Storing Sensitive Secrets'), findsOneWidget);
    expect(find.textContaining('match your search'), findsNothing);
  });

  testWidgets('Learn hub type filter limits the visible section', (
    tester,
  ) async {
    await _openLearnTab(tester);

    final guidanceChip = find.widgetWithText(FilterChip, 'Guidance');
    await tester.ensureVisible(guidanceChip);
    await tester.pumpAndSettle();
    await tester.tap(guidanceChip);
    await tester.pumpAndSettle();

    expect(find.text('Guidance (5)'), findsOneWidget);
    expect(find.text('Definitions (5)'), findsNothing);
    expect(find.text('Where to Begin in 5 Minutes'), findsOneWidget);
  });

  testWidgets('Responsibility card toggles the acknowledgement checklist', (
    tester,
  ) async {
    final controller = await _openLearnTab(tester);

    final checkbox = find.byType(Checkbox).first;
    await tester.ensureVisible(checkbox);
    await tester.pumpAndSettle();

    expect(controller.isResponsibilityChecked('resp-accurate-entries'), isTrue);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(controller.isResponsibilityChecked('resp-accurate-entries'), isFalse);
    expect(find.textContaining('1 of 5 acknowledged'), findsOneWidget);
  });

  testWidgets('Bookmark button updates controller bookmarks', (tester) async {
    final controller = await _openLearnTab(tester);

    final bookmark = find.byTooltip('Remove bookmark').first;
    await tester.ensureVisible(bookmark);
    await tester.pumpAndSettle();

    await tester.tap(bookmark);
    await tester.pumpAndSettle();

    expect(controller.isBookmarked('def-awareness-tracker'), isFalse);
  });

  testWidgets('Tapping a guide opens the detail view with full content', (
    tester,
  ) async {
    await _openLearnTab(tester);

    final guide = find.text('Awareness Tracker');
    await tester.ensureVisible(guide);
    await tester.pumpAndSettle();
    await tester.tap(guide);
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Create Tracker Record'), findsOneWidget);
    expect(find.textContaining('turns scattered notes'), findsOneWidget);
  });
}
