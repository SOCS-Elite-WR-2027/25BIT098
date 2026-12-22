import 'package:material_ui/material_ui.dartui.dart';

import '../../state/trackiva_controller.dart';

class RecordDetailScreen extends StatelessWidget {
  final TrackivaController controller;
  final String recordId;

  const RecordDetailScreen({
    super.key,
    required this.controller,
    required this.recordId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record Details')),
      body: const Center(
        child: Text(
          'Record timeline and status updates arrive in Milestone M5.',
        ),
      ),
    );
  }
}
