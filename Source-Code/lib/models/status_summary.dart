import '../core/utils/date_formatter.dart';
import 'tracker_record.dart';

class StatusSummary {
  final int totalRecords;
  final Map<RecordStatus, int> countsByStatus;
  final Map<RecordCategory, int> countsByCategory;
  final Map<RecordPriority, int> countsByPriority;
  final int overdueCount;
  final int checkedResponsibilities;
  final int totalResponsibilities;
  final int bookmarkedResources;
  final int totalUpdates;
  final DateTime generatedAt;

  const StatusSummary({
    required this.totalRecords,
    required this.countsByStatus,
    required this.countsByCategory,
    required this.countsByPriority,
    required this.overdueCount,
    required this.checkedResponsibilities,
    required this.totalResponsibilities,
    required this.bookmarkedResources,
    required this.totalUpdates,
    required this.generatedAt,
  });

  int get completedCount => countsByStatus[RecordStatus.completed] ?? 0;
  int get inProgressCount => countsByStatus[RecordStatus.inProgress] ?? 0;
  int get needsReviewCount => countsByStatus[RecordStatus.needsReview] ?? 0;
  int get notStartedCount => countsByStatus[RecordStatus.notStarted] ?? 0;

  double get completionRate =>
      totalRecords == 0 ? 0.0 : completedCount / totalRecords;

  int get completionPercent => (completionRate * 100).round();

  double get checklistRate => totalResponsibilities == 0
      ? 0.0
      : checkedResponsibilities / totalResponsibilities;

  int get checklistPercent => (checklistRate * 100).round();

  factory StatusSummary.compute({
    required List<TrackerRecord> records,
    required int checkedResponsibilities,
    required int totalResponsibilities,
    required int bookmarkedResources,
    DateTime? generatedAt,
  }) {
    final byStatus = {for (final s in RecordStatus.values) s: 0};
    final byCategory = {for (final c in RecordCategory.values) c: 0};
    final byPriority = {for (final p in RecordPriority.values) p: 0};
    var overdue = 0;
    var updates = 0;

    for (final record in records) {
      byStatus[record.status] = (byStatus[record.status] ?? 0) + 1;
      byCategory[record.category] = (byCategory[record.category] ?? 0) + 1;
      byPriority[record.priority] = (byPriority[record.priority] ?? 0) + 1;
      if (record.isOverdue) overdue++;
      updates += record.updates.length;
    }

    return StatusSummary(
      totalRecords: records.length,
      countsByStatus: byStatus,
      countsByCategory: byCategory,
      countsByPriority: byPriority,
      overdueCount: overdue,
      checkedResponsibilities: checkedResponsibilities,
      totalResponsibilities: totalResponsibilities,
      bookmarkedResources: bookmarkedResources,
      totalUpdates: updates,
      generatedAt: generatedAt ?? DateTime.now(),
    );
  }

  String toPlainTextReport() {
    final buffer = StringBuffer()
      ..writeln('TRACKIVA — AWARENESS STATUS SUMMARY')
      ..writeln('Generated: ${DateFormatter.dateTime(generatedAt)}')
      ..writeln('----------------------------------------')
      ..writeln('Total Records: $totalRecords')
      ..writeln('Completion Rate: $completionPercent% ($completedCount/$totalRecords)')
      ..writeln('In Progress: $inProgressCount')
      ..writeln('Needs Review: $needsReviewCount')
      ..writeln('Not Started: $notStartedCount')
      ..writeln('Overdue Records: $overdueCount')
      ..writeln('Total Update Entries: $totalUpdates')
      ..writeln()
      ..writeln('BY CATEGORY:');

    for (final category in RecordCategory.values) {
      final count = countsByCategory[category] ?? 0;
      if (count > 0) {
        buffer.writeln('  - ${category.label}: $count');
      }
    }

    buffer
      ..writeln()
      ..writeln('LEARNING PROGRESS:')
      ..writeln(
        '  - Responsibilities Checklist: $checkedResponsibilities/$totalResponsibilities ($checklistPercent%)',
      )
      ..writeln('  - Bookmarked Guides: $bookmarkedResources');

    return buffer.toString().trimRight();
  }
}
