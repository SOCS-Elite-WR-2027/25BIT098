import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/data/local_storage_service.dart';
import 'package:trackiva/models/status_summary.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/state/trackiva_controller.dart';

import 'support/fake_auth_service.dart';
import 'support/test_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'TrackivaController initializes with seeded records and guides',
    () async {
      final storage = await LocalStorageService.create();
      final controller = TrackivaController(
        storage: storage,
        authService: FakeAuthService(),
      );
      await controller.initialize();

      expect(controller.initialized, isTrue);
      expect(controller.records.length, 6);
      expect(controller.resources.length, 20);
      expect(controller.summary.totalRecords, 6);
      expect(controller.summary.completedCount, 2);
    },
  );

  test('TrackerRecord JSON round-trip preserves fields and updates', () {
    final now = DateTime(2026, 12, 21, 10, 30);
    final original = TrackerRecord(
      id: 'rec-test',
      title: 'Verify Awareness Policy',
      category: RecordCategory.rights,
      status: RecordStatus.inProgress,
      priority: RecordPriority.high,
      summary: 'Check policy sections and log updates.',
      ownerOrSource: 'Handbook',
      targetDate: now.add(const Duration(days: 5)),
      createdAt: now,
      updatedAt: now,
    );

    final decoded = TrackerRecord.fromJson(original.toJson());
    expect(decoded.id, original.id);
    expect(decoded.title, original.title);
    expect(decoded.category, original.category);
    expect(decoded.status, original.status);
    expect(decoded.priority, original.priority);
    expect(decoded.ownerOrSource, original.ownerOrSource);
  });

  test('StatusSummary generates readable plain-text report', () {
    final summary = StatusSummary.compute(
      records: const [],
      checkedResponsibilities: 2,
      totalResponsibilities: 5,
      bookmarkedResources: 1,
      generatedAt: DateTime(2026, 12, 21, 12, 0),
    );
    final report = summary.toPlainTextReport();
    expect(report, contains('TRACKIVA — AWARENESS STATUS SUMMARY'));
    expect(report, contains('Responsibilities Checklist: 2/5 (40%)'));
  });

  test(
    'LocalStorageService persists records and checklist across reloads',
    () async {
      final storage = await LocalStorageService.create();
      final first = TrackivaController(
        storage: storage,
        authService: FakeAuthService(),
      );
      await first.initialize();
      await first.addRecord(
        title: 'Confirm Support Contacts',
        category: RecordCategory.guidance,
        status: RecordStatus.notStarted,
        priority: RecordPriority.medium,
        summary: 'Verify current contacts.',
      );
      await first.toggleResponsibility('resp-regular-review');

      final second = TrackivaController(
        storage: storage,
        authService: FakeAuthService(),
      );
      await second.initialize();
      expect(second.records.length, 7);
      expect(second.isResponsibilityChecked('resp-regular-review'), isTrue);
    },
  );

  testWidgets('AppShell renders all 4 tabs and switches destinations', (
    tester,
  ) async {
    final controller = await createSignedInController();

    await tester.pumpWidget(TrackivaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Trackiva'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));

    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('Awareness Tracker'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Learn Hub'), findsOneWidget);

    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Status Summary'), findsOneWidget);
  });
}
