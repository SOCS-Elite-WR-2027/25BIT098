import 'package:material_ui/material_ui.dart';

import '../../models/awareness_resource.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/resource_type_chip.dart';
import '../tracker/record_form_screen.dart';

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

  void _createRecord(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          controller: controller,
          initialTitle: resource.title,
          initialCategory: resource.type.defaultCategory,
          initialSummary: resource.shortDescription,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final color = resourceTypeColor(resource.type, dark: isDark);
        final isBookmarked = controller.isBookmarked(resource.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(resource.type.label),
            actions: [
              IconButton(
                tooltip: isBookmarked
                    ? 'Remove bookmark'
                    : 'Bookmark this guide',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? color : null,
                ),
                onPressed: () => controller.toggleBookmark(resource.id),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ResourceTypeChip(type: resource.type),
                      const Spacer(),
                      if (isBookmarked)
                        Text(
                          'Bookmarked',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    resource.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.16 : 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: color.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      resource.shortDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(icon: Icons.notes_rounded, label: 'Overview'),
                  const SizedBox(height: 8),
                  Text(
                    resource.fullContent,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                  ),
                  if (resource.keyPoints.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _SectionTitle(
                      icon: Icons.checklist_rounded,
                      label: 'Key Points',
                    ),
                    const SizedBox(height: 8),
                    for (final point in resource.keyPoints)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (resource.example != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: isDark ? 0.5 : 0.6),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 18,
                                  color: color,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Example',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              resource.example!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (resource.tags.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in resource.tags)
                          Chip(
                            label: Text(tag),
                            visualDensity: VisualDensity.compact,
                            side: BorderSide(
                              color: color.withValues(alpha: 0.3),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              controller.toggleBookmark(resource.id),
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_remove_outlined
                                : Icons.bookmark_add_outlined,
                          ),
                          label: Text(
                            isBookmarked ? 'Remove bookmark' : 'Bookmark',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: () => _createRecord(context),
                          icon: const Icon(Icons.add_task_rounded),
                          label: const Text('Create Tracker Record'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
