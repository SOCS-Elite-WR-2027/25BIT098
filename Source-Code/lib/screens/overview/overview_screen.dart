import 'package:material_ui/material_ui.dartui.dart';

import '../../core/constants/app_constants.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/responsive_body.dart';

class OverviewScreen extends StatelessWidget {
  final TrackivaController controller;
  final ValueChanged<int> onNavigateToTab;

  const OverviewScreen({
    super.key,
    required this.controller,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = controller.summary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              controller.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              final next = controller.themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              controller.setThemeMode(next);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.track_changes_rounded,
                            color: theme.colorScheme.onPrimaryContainer,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Welcome to ${AppConstants.appName}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your offline-first awareness resource and status tracker is ready. '
                        'Explore core definitions, rights, responsibilities, and guidance — '
                        'or jump straight into tracking records.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => onNavigateToTab(2),
                            icon: const Icon(Icons.menu_book_rounded, size: 18),
                            label: const Text('Start Learning'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => onNavigateToTab(1),
                            icon: const Icon(
                              Icons.checklist_rtl_rounded,
                              size: 18,
                            ),
                            label: const Text('Open Tracker'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Foundation Ready (M1)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        icon: Icons.folder_copy_outlined,
                        label: 'Loaded starter records',
                        value: '${summary.totalRecords}',
                      ),
                      const Divider(height: 20),
                      _InfoRow(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Completed records',
                        value:
                            '${summary.completedCount} (${summary.completionPercent}%)',
                      ),
                      const Divider(height: 20),
                      _InfoRow(
                        icon: Icons.library_books_outlined,
                        label: 'Awareness guides available',
                        value: '${controller.resources.length}',
                      ),
                      const Divider(height: 20),
                      _InfoRow(
                        icon: Icons.bookmark_outline_rounded,
                        label: 'Checklist progress',
                        value:
                            '${summary.checkedResponsibilities}/${summary.totalResponsibilities}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
