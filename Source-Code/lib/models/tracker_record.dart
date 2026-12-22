import 'record_update.dart';

enum RecordCategory {
  definition('Definitions'),
  rights('Rights'),
  responsibility('Responsibilities'),
  guidance('Guidance'),
  general('General');

  final String label;
  const RecordCategory(this.label);
}

enum RecordStatus {
  notStarted('Not Started'),
  inProgress('In Progress'),
  needsReview('Needs Review'),
  completed('Completed');

  final String label;
  const RecordStatus(this.label);
}

enum RecordPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  final String label;
  const RecordPriority(this.label);
}

class TrackerRecord {
  final String id;
  final String title;
  final RecordCategory category;
  final RecordStatus status;
  final RecordPriority priority;
  final String summary;
  final String ownerOrSource;
  final DateTime? targetDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RecordUpdate> updates;

  const TrackerRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.priority,
    required this.summary,
    this.ownerOrSource = '',
    this.targetDate,
    required this.createdAt,
    required this.updatedAt,
    this.updates = const [],
  });

  bool get isOverdue {
    if (targetDate == null || status == RecordStatus.completed) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(targetDate!.year, targetDate!.month, targetDate!.day);
    return due.isBefore(today);
  }

  TrackerRecord copyWith({
    String? id,
    String? title,
    RecordCategory? category,
    RecordStatus? status,
    RecordPriority? priority,
    String? summary,
    String? ownerOrSource,
    DateTime? targetDate,
    bool clearTargetDate = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<RecordUpdate>? updates,
  }) {
    return TrackerRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      summary: summary ?? this.summary,
      ownerOrSource: ownerOrSource ?? this.ownerOrSource,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updates: updates ?? this.updates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'status': status.name,
      'priority': priority.name,
      'summary': summary,
      'ownerOrSource': ownerOrSource,
      'targetDate': targetDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'updates': updates.map((u) => u.toJson()).toList(),
    };
  }

  factory TrackerRecord.fromJson(Map<String, dynamic> json) {
    final rawUpdates = (json['updates'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(RecordUpdate.fromJson)
        .toList();

    return TrackerRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Record',
      category: RecordCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => RecordCategory.general,
      ),
      status: RecordStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RecordStatus.notStarted,
      ),
      priority: RecordPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => RecordPriority.medium,
      ),
      summary: json['summary'] as String? ?? '',
      ownerOrSource: json['ownerOrSource'] as String? ?? '',
      targetDate: json['targetDate'] != null
          ? DateTime.tryParse(json['targetDate'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      updates: rawUpdates,
    );
  }
}
