import 'package:material_ui/material_ui.dartui.dart';

import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';

class RecordFormScreen extends StatelessWidget {
  final TrackivaController controller;
  final TrackerRecord? existingRecord;

  const RecordFormScreen({
    super.key,
    required this.controller,
    this.existingRecord,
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
