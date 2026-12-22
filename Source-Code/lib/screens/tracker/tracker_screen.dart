import 'package:material_ui/material_ui.dartui.dart';

import '../../state/trackiva_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/responsive_body.dart';

class TrackerScreen extends StatelessWidget {
  final TrackivaController controller;

  const TrackerScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Awareness Tracker')),
      body: ResponsiveBody(
        child: EmptyStateView(
          icon: Icons.checklist_rtl_rounded,
          title: '${controller.records.length} records loaded',
          message: 'Full search, status filtering, and create/edit/delete forms arrive in Milestone M4.',
        ),
      ),
    );
  }
}
