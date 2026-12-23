import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/state/trackiva_controller.dart';

Future<TrackivaController> _openSummaryTab(WidgetTester tester) async {
  final controller = TrackivaController();
  await controller.initialize();
  await controller.signIn(email: 'tester@example.com');
  await tester.pumpWidget(TrackivaApp(controller: controller));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Summary'));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('Summary shows snapshot, breakdowns, report, and settings', (
    tester,
  ) async {
    await _openSummaryTab(tester);

    expect(find.text('Status Summary'), findsOneWidget);
    expect(find.text('Current Status Snapshot'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.textContaining('2 of 6 records completed'), findsOneWidget);
    expect(find.text('Status Breakdown'), findsOneWidget);
    expect(find.text('Category Breakdown'), findsOneWidget);
    expect(find.text('Learning Progress'), findsOneWidget);
    expect(find.text('Plain-Text Report'), findsOneWidget);
    expect(find.textContaining('AWARENESS STATUS SUMMARY'), findsOneWidget);
    expect(find.text('Copy Report'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Reset Demo Data'), findsOneWidget);
  });

  testWidgets('Copy Report places the plain-text report on the clipboard', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await _openSummaryTab(tester);

    final copyButton = find.text('Copy Report');
    await tester.ensureVisible(copyButton);
    await tester.pumpAndSettle();
    await tester.tap(copyButton);
    await tester.pumpAndSettle();

    expect(copied, isNotNull);
    expect(copied, contains('TRACKIVA'));
    expect(copied, contains('Total Records: 6'));
    expect(find.text('Report copied to clipboard'), findsOneWidget);
  });

  testWidgets('Theme selector switches the app theme mode', (tester) async {
    final controller = await _openSummaryTab(tester);

    final darkSegment = find.text('Dark');
    await tester.ensureVisible(darkSegment);
    await tester.pumpAndSettle();
    await tester.tap(darkSegment);
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.light);
  });

  testWidgets('Reset Demo Data restores the seeded records after confirm', (
    tester,
  ) async {
    final controller = await _openSummaryTab(tester);

    await controller.addRecord(
      title: 'Temporary Reset Check',
      category: RecordCategory.general,
      status: RecordStatus.notStarted,
      priority: RecordPriority.low,
      summary: 'Added only to verify the reset flow.',
    );
    await tester.pumpAndSettle();
    expect(controller.records.length, 7);

    final resetButton = find.text('Reset Demo Data');
    await tester.ensureVisible(resetButton);
    await tester.pumpAndSettle();
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(find.text('Reset demo data?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(controller.records.length, 6);
    expect(controller.findRecord('rec-privacy-notice'), isNotNull);
    expect(find.text('Demo data restored'), findsOneWidget);
  });

  testWidgets('Summary shows an empty state when all records are removed', (
    tester,
  ) async {
    final controller = TrackivaController();
    await controller.initialize();
    await controller.signIn(email: 'tester@example.com');
    for (final record in controller.records.toList()) {
      await controller.deleteRecord(record.id);
    }
    await tester.pumpWidget(TrackivaApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();

    expect(find.text('0%'), findsOneWidget);
    expect(find.textContaining('0 of 0 records completed'), findsOneWidget);
    expect(find.textContaining('No records yet'), findsOneWidget);
    expect(
      find.text('Category distribution appears once records exist.'),
      findsOneWidget,
    );
    expect(find.textContaining('Total Records: 0'), findsOneWidget);
  });
}
