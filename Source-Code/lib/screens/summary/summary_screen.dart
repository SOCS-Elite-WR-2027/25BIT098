import 'package:material_ui/material_ui.dartui.dart';

import '../../state/trackiva_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/responsive_body.dart';

class SummaryScreen extends StatelessWidget {
  final TrackivaController controller;

  const SummaryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Summary')),
      body: ResponsiveBody(
        child: EmptyStateView(
          icon: Icons.analytics_rounded,
          title: '${controller.summary.completionPercent}% complete',
          message: 'Full status breakdown, copyable plain-text report, and settings arrive in Milestone M6.',
        ),
      ),
    );
  }
}
