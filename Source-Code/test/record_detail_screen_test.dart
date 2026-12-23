import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/state/trackiva_controller.dart';

Future<TrackivaController> _openRecordDetail(
  WidgetTester tester, {
  String title = 'Review Data Privacy Notice',
}) async {
  final controller = TrackivaController();
  await controller.initialize();
  await controller.signIn(email: 'tester@example.com');
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tracker'));
  await tester.pumpAndSettle();

  final recordTitle = find.text(title);
  await tester.ensureVisible(recordTitle);
  await tester.pumpAndSettle();
  await tester.tap(recordTitle);
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('Detail view renders header, composer, and seeded history', (
    tester,
  ) async {
    await _openRecordDetail(tester);

    expect(find.text('Record Details'), findsOneWidget);
    expect(find.text('Review Data Privacy Notice'), findsOneWidget);
    expect(find.text('Quick Status Update'), findsOneWidget);
    expect(find.text('Add Update Note'), findsOneWidget);
    expect(find.text('Update History'), findsOneWidget);
    expect(find.text('3 entries'), findsOneWidget);
    expect(find.textContaining('Confirmed contact channel'), findsOneWidget);
    expect(find.text('Policy Handbook v2.4'), findsOneWidget);
  });

  testWidgets('Quick status chip logs a timestamped status change', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    final chip = find.widgetWithText(ChoiceChip, 'Needs Review');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    final record = controller.findRecord('rec-privacy-notice')!;
    expect(record.status, RecordStatus.needsReview);
    expect(record.updates.length, 4);
    final latest = record.updates.last;
    expect(latest.previousStatus, RecordStatus.completed);
    expect(latest.newStatus, RecordStatus.needsReview);
    expect(latest.note, contains('Changed status'));
    expect(find.text('4 entries'), findsOneWidget);
  });

  testWidgets('Adding an update note appends it to the history', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    const note = 'Confirmed via email with the privacy office.';
    await tester.enterText(find.byType(TextField).first, note);
    final addButton = find.text('Add Update');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final record = controller.findRecord('rec-privacy-notice')!;
    expect(record.updates.length, 4);
    expect(record.updates.last.note, note);
    expect(record.status, RecordStatus.completed);
    expect(find.text(note), findsOneWidget);
    expect(find.text('4 entries'), findsOneWidget);
  });

  testWidgets('Composer can change status together with a note', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    await tester.enterText(
      find.byType(TextField).first,
      'Reopened to double-check the retention clause.',
    );

    final dropdown = find.byType(DropdownButton<RecordStatus>);
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('In Progress').last);
    await tester.pumpAndSettle();

    final addButton = find.text('Add Update');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final record = controller.findRecord('rec-privacy-notice')!;
    expect(record.status, RecordStatus.inProgress);
    expect(record.updates.length, 4);
    expect(
      record.updates.last.note,
      'Reopened to double-check the retention clause.',
    );
    expect(record.updates.last.previousStatus, RecordStatus.completed);
    expect(record.updates.last.newStatus, RecordStatus.inProgress);
  });

  testWidgets('Empty update submission is rejected with a message', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    final addButton = find.text('Add Update');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Add a note or choose a new status first.'),
      findsOneWidget,
    );
    expect(controller.findRecord('rec-privacy-notice')!.updates.length, 3);
  });

  testWidgets('Editing from the detail screen saves and refreshes the view', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Review Revised Privacy Notice',
    );
    final saveButton = find.text('Save Changes');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Record Details'), findsOneWidget);
    expect(find.text('Review Revised Privacy Notice'), findsOneWidget);
    expect(
      controller.findRecord('rec-privacy-notice')!.title,
      'Review Revised Privacy Notice',
    );
  });

  testWidgets('Deleting from the detail screen removes the record and pops', (
    tester,
  ) async {
    final controller = await _openRecordDetail(tester);

    await tester.tap(find.byTooltip('Delete record'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(controller.records.length, 5);
    expect(find.text('Awareness Tracker'), findsOneWidget);
    expect(find.text('Review Data Privacy Notice'), findsNothing);
  });
}
