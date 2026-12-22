import 'package:material_ui/material_ui.dart';

import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';

class RecordFormScreen extends StatelessWidget {
  final TrackivaController controller;
  final TrackerRecord? existingRecord;
  final String? initialTitle;
  final RecordCategory? initialCategory;
  final String? initialSummary;

  const RecordFormScreen({
    super.key,
    required this.controller,
    this.existingRecord,
    this.initialTitle,
    this.initialCategory,
    this.initialSummary,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(existingRecord == null ? 'New Record' : 'Edit Record'),
      ),
      body: const Center(child: Text('Record form arrives in Milestone M4.')),
    );
  }
}
