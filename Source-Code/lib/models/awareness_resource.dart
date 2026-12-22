import 'tracker_record.dart';

enum ResourceType {
  definition('Definitions', RecordCategory.definition),
  right('Rights', RecordCategory.rights),
  responsibility('Responsibilities', RecordCategory.responsibility),
  guidance('Guidance', RecordCategory.guidance);

  final String label;
  final RecordCategory defaultCategory;
  const ResourceType(this.label, this.defaultCategory);
}

class AwarenessResource {
  final String id;
  final ResourceType type;
  final String title;
  final String shortDescription;
  final String fullContent;
  final List<String> keyPoints;
  final List<String> tags;
  final String? example;

  const AwarenessResource({
    required this.id,
    required this.type,
    required this.title,
    required this.shortDescription,
    required this.fullContent,
    required this.keyPoints,
    this.tags = const [],
    this.example,
  });
}
