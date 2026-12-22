import 'package:material_ui/material_ui.dartui.dart';

import '../../state/trackiva_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/responsive_body.dart';

class LearnScreen extends StatelessWidget {
  final TrackivaController controller;
  final VoidCallback onNavigateToTracker;

  const LearnScreen({
    super.key,
    required this.controller,
    required this.onNavigateToTracker,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn Hub')),
      body: ResponsiveBody(
        child: EmptyStateView(
          icon: Icons.menu_book_rounded,
          title: '${controller.resources.length} awareness guides ready',
          message: 'Structured Definitions, Rights, Responsibilities checklist, and Guidance tabs arrive in Milestone M3.',
        ),
      ),
    );
  }
}
