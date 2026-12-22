import 'tracker_record.dart';

class RecordUpdate {
  final String id;
  final DateTime timestamp;
  final String note;
  final RecordStatus? previousStatus;
  final RecordStatus? newStatus;

  const RecordUpdate({
    required this.id,
    required this.timestamp,
    required this.note,
    this.previousStatus,
    this.newStatus,
  });

  bool get isStatusChange =>
      previousStatus != null && newStatus != null && previousStatus != newStatus;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
      'previousStatus': previousStatus?.name,
      'newStatus': newStatus?.name,
    };
  }

  factory RecordUpdate.fromJson(Map<String, dynamic> json) {
    return RecordUpdate(
      id: json['id'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
      previousStatus: _parseStatus(json['previousStatus'] as String?),
      newStatus: _parseStatus(json['newStatus'] as String?),
    );
  }

  static RecordStatus? _parseStatus(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final value in RecordStatus.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
