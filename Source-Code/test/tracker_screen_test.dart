import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/state/trackiva_controller.dart';

Future<TrackivaController> _openTrackerTab(WidgetTester tester) async {
  final controller = TrackivaController();
  await controller.initialize();
  await controller.signIn(email: 'tester@example.com');
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tracker'));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('Tracker lists seeded records with badges and counts', (
    tester,
  ) async {
    await _openTrackerTab(tester);

    expect(find.text('Awareness Tracker'), findsOneWidget);
    expect(find.text('6 / 6'), findsOneWidget);
    expect(find.text('Review Data Privacy Notice'), findsOneWidget);
    expect(find.text('Set Up Weekly Awareness Check-In'), findsOneWidget);
    expect(find.text('Overdue'), findsWidgets);
    expect(find.text('High priority'), findsWidgets);
  });

  testWidgets('Tracker search narrows the list by keyword', (tester) async {
    await _openTrackerTab(tester);

    await tester.enterText(find.byType(TextField), 'quarterly');
    await tester.pumpAndSettle();

    expect(find.text('Prepare Quarterly Status Snapshot'), findsOneWidget);
    expect(find.text('Review Data Privacy Notice'), findsNothing);
    expect(find.text('1 / 6'), findsOneWidget);
  });

  testWidgets('Status and category filters combine correctly', (tester) async {
    await _openTrackerTab(tester);

    final rightsChip = find.widgetWithText(FilterChip, 'Rights');
    await tester.ensureVisible(rightsChip);
    await tester.pumpAndSettle();
    await tester.tap(rightsChip);
    await tester.pumpAndSettle();

    expect(find.text('Review Data Privacy Notice'), findsOneWidget);
    expect(find.text('Review Accessibility & Support Rights'), findsOneWidget);
    expect(find.text('2 / 6'), findsOneWidget);

    final completedChip = find.widgetWithText(FilterChip, 'Completed');
    await tester.ensureVisible(completedChip);
    await tester.pumpAndSettle();
    await tester.tap(completedChip);
    await tester.pumpAndSettle();

    expect(find.text('Review Data Privacy Notice'), findsOneWidget);
    expect(find.text('Review Accessibility & Support Rights'), findsNothing);
    expect(find.text('1 / 6'), findsOneWidget);
  });

  testWidgets('Sorting by title orders records alphabetically', (tester) async {
    await _openTrackerTab(tester);

    await tester.tap(find.text('Recently updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title A-Z'));
    await tester.pumpAndSettle();

    final first = tester.getTopLeft(
      find.text('Document Core Awareness Definitions'),
    );
    final second = tester.getTopLeft(
      find.text('Prepare Quarterly Status Snapshot'),
    );
    expect(first.dy, second.dy);
    expect(first.dx, lessThan(second.dx));
  });

  testWidgets('Creating a record through the form adds it to the list', (
    tester,
  ) async {
    final controller = await _openTrackerTab(tester);

    await tester.tap(find.text('New Record'));
    await tester.pumpAndSettle();

    expect(find.text('New Record'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Confirm Emergency Contacts',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Verify the current escalation contacts are reachable.',
    );
    final saveButton = find.text('Create Record');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(controller.records.length, 7);
    expect(find.text('Confirm Emergency Contacts'), findsOneWidget);
    expect(find.text('7 / 7'), findsOneWidget);
  });

  testWidgets('Form validates that a title is required', (tester) async {
    await _openTrackerTab(tester);

    await tester.tap(find.text('New Record'));
    await tester.pumpAndSettle();

    final saveButton = find.text('Create Record');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title'), findsOneWidget);
  });

  testWidgets('Editing a record updates its title and history', (tester) async {
    final controller = await _openTrackerTab(tester);

    final title = find.text('Review Data Privacy Notice');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();

    expect(find.text('Record Details'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Record'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Review Updated Privacy Notice',
    );
    final saveButton = find.text('Save Changes');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Review Updated Privacy Notice'),
      findsOneWidget,
    );
    final updated = controller.findRecord('rec-privacy-notice');
    expect(updated!.updates.length, 4);
  });

  testWidgets('Deleting a record removes it after confirmation', (
    tester,
  ) async {
    final controller = await _openTrackerTab(tester);

    final title = find.text('Prepare Quarterly Status Snapshot');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete record'));
    await tester.pumpAndSettle();
    expect(find.text('Delete record?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(controller.records.length, 5);
    expect(find.text('Prepare Quarterly Status Snapshot'), findsNothing);
  });
}
