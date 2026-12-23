import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/app.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/state/trackiva_controller.dart';

void main() {
  testWidgets(
    'OverviewScreen renders KPI cards, progress ring, categories, and updates',
    (tester) async {
      final controller = TrackivaController();
      await controller.initialize();
      await controller.signIn(email: 'tester@example.com');

      await tester.pumpWidget(TrackivaApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Trackiva'), findsOneWidget);
      expect(find.text('Total Records'), findsOneWidget);
      expect(find.text('Completed'), findsWidgets);
      expect(find.text('In Progress'), findsWidgets);
      expect(find.text('Needs Review'), findsWidgets);
      expect(find.text('Overall Progress'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);
      expect(find.text('Category Breakdown'), findsOneWidget);
      expect(find.text('Definitions'), findsOneWidget);
      expect(find.text('Rights'), findsOneWidget);
      expect(find.text('Responsibilities'), findsOneWidget);
      expect(find.text('Guidance'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Recent Updates'), findsOneWidget);
      expect(find.text('Review Data Privacy Notice'), findsOneWidget);
    },
  );

  testWidgets('OverviewScreen refreshes metrics when a record is added', (
    tester,
  ) async {
    final controller = TrackivaController();
    await controller.initialize();
    await controller.signIn(email: 'tester@example.com');

    await tester.pumpWidget(TrackivaApp(controller: controller));
    await tester.pumpAndSettle();

    await controller.addRecord(
      title: 'New Awareness Check',
      category: RecordCategory.general,
      status: RecordStatus.inProgress,
      priority: RecordPriority.medium,
      summary: 'Added from the overview widget test.',
    );
    await tester.pumpAndSettle();

    expect(find.text('7'), findsOneWidget);
    expect(find.text('New Awareness Check'), findsOneWidget);
  });

  testWidgets('Overview quick action opens the Tracker tab', (tester) async {
    final controller = TrackivaController();
    await controller.initialize();
    await controller.signIn(email: 'tester@example.com');

    await tester.pumpWidget(TrackivaApp(controller: controller));
    await tester.pumpAndSettle();

    final openTracker = find.text('Open Tracker');
    await tester.ensureVisible(openTracker);
    await tester.pumpAndSettle();
    await tester.tap(openTracker);
    await tester.pumpAndSettle();

    expect(find.text('Awareness Tracker'), findsOneWidget);
  });
}
