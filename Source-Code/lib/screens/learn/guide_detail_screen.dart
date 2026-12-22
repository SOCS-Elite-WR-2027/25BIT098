import 'package:material_ui/material_ui.dartui.dart';

import '../../models/awareness_resource.dart';
import '../../state/trackiva_controller.dart';

class GuideDetailScreen extends StatelessWidget {
  final TrackivaController controller;
  final AwarenessResource resource;
  final VoidCallback? onCreatedRecord;

  const GuideDetailScreen({
    super.key,
    required this.controller,
    required this.resource,
    this.onCreatedRecord,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(resource.title)),
      body: const Center(
        child: Text('Guide detail view arrives in Milestone M3.'),
      ),
    );
  }
}
