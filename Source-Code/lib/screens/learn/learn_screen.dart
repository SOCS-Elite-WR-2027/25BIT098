import 'package:material_ui/material_ui.dart';

import '../../models/awareness_resource.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/resource_type_chip.dart';
import 'guide_detail_screen.dart';

class LearnScreen extends StatefulWidget {
  final TrackivaController controller;
  final VoidCallback onNavigateToTracker;

  const LearnScreen({
    super.key,
    required this.controller,
    required this.onNavigateToTracker,
  });

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  ResourceType? _selectedType;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AwarenessResource> get _filtered {
    final query = _query.trim().toLowerCase();
    return widget.controller.resources.where((resource) {
      if (_selectedType != null && resource.type != _selectedType) {
        return false;
      }
      if (query.isEmpty) return true;
      final haystack = [
        resource.title,
        resource.shortDescription,
        resource.fullContent,
        ...resource.tags,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList(growable: false);
  }

  void _openResource(AwarenessResource resource) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GuideDetailScreen(
          controller: widget.controller,
          resource: resource,
          onCreatedRecord: widget.onNavigateToTracker,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn Hub'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(
                  Icons.bookmark_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${controller.bookmarks.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LearnHeader(controller: controller),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search definitions, rights, guidance...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),
              _TypeFilterBar(
                selectedType: _selectedType,
                onSelected: (type) => setState(() => _selectedType = type),
              ),
              const SizedBox(height: 16),
              ..._buildSections(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSections(BuildContext context) {
    final resources = _filtered;
    if (resources.isEmpty) {
      return [
        const SizedBox(height: 32),
        Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 42,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'No guides match your search',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Try a different keyword or switch to the All filter.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ];
    }

    final types = _selectedType == null
        ? ResourceType.values
        : [_selectedType!];

    final widgets = <Widget>[];
    for (final type in types) {
      final sectionResources = resources
          .where((r) => r.type == type)
          .toList(growable: false);
      if (sectionResources.isEmpty) continue;
      widgets.add(
        _SectionHeader(
          type: type,
          count: sectionResources.length,
          checked: widget.controller.checkedResponsibilities.length,
          total: widget.controller.totalResponsibilities,
        ),
      );
      widgets.add(const SizedBox(height: 10));
      widgets.add(
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720 ? 2 : 1;
            const gap = 12.0;
            final cardWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final resource in sectionResources)
                  SizedBox(
                    width: cardWidth,
                    child: _ResourceCard(
                      resource: resource,
                      controller: widget.controller,
                      onTap: () => _openResource(resource),
                    ),
                  ),
              ],
            );
          },
        ),
      );
      widgets.add(const SizedBox(height: 20));
    }
    return widgets;
  }
}

class _LearnHeader extends StatelessWidget {
  final TrackivaController controller;

  const _LearnHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimaryContainer;
    final checked = controller.checkedResponsibilities.length;
    final total = controller.totalResponsibilities;
    final progress = total == 0 ? 0.0 : checked / total;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_rounded, size: 28, color: foreground),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Structured Awareness Resource',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Definitions, rights, responsibilities, and practical guidance.',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: foreground.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _HeaderStat(
                  icon: Icons.auto_stories_outlined,
                  label: 'Guides',
                  value: '${controller.resources.length}',
                  foreground: foreground,
                ),
                _HeaderStat(
                  icon: Icons.bookmark_added_outlined,
                  label: 'Bookmarks',
                  value: '${controller.bookmarks.length}',
                  foreground: foreground,
                ),
                _HeaderStat(
                  icon: Icons.fact_check_outlined,
                  label: 'Checklist',
                  value: '$checked / $total',
                  foreground: foreground,
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: foreground.withValues(alpha: 0.15),
                color: foreground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$checked of $total responsibilities acknowledged',
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color foreground;

  const _HeaderStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeFilterBar extends StatelessWidget {
  final ResourceType? selectedType;
  final ValueChanged<ResourceType?> onSelected;

  const _TypeFilterBar({
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            icon: Icons.apps_rounded,
            selected: selectedType == null,
            onTap: () => onSelected(null),
          ),
          for (final type in ResourceType.values) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: type.label,
              icon: resourceTypeIcon(type),
              selected: selectedType == type,
              onTap: () => onSelected(type),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 16,
        color: selected
            ? theme.colorScheme.onSecondaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
      label: Text(label),
      onSelected: (_) => onTap(),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final ResourceType type;
  final int count;
  final int checked;
  final int total;

  const _SectionHeader({
    required this.type,
    required this.count,
    required this.checked,
    required this.total,
  });

  String get _description {
    switch (type) {
      case ResourceType.definition:
        return 'Core terms every awareness tracker should understand.';
      case ResourceType.right:
        return 'What you are entitled to when information or obligations change.';
      case ResourceType.responsibility:
        return 'Practical habits that keep your records reliable.';
      case ResourceType.guidance:
        return 'Step-by-step advice for getting started and staying current.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = resourceTypeColor(type, dark: isDark);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.2 : 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(resourceTypeIcon(type), size: 20, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${type.label} ($count)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                type == ResourceType.responsibility
                    ? '$_description $checked of $total acknowledged.'
                    : _description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final AwarenessResource resource;
  final TrackivaController controller;
  final VoidCallback onTap;

  const _ResourceCard({
    required this.resource,
    required this.controller,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = resourceTypeColor(resource.type, dark: isDark);
    final isResponsibility = resource.type == ResourceType.responsibility;
    final isChecked = controller.isResponsibilityChecked(resource.id);
    final isBookmarked = controller.isBookmarked(resource.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      resourceTypeIcon(resource.type),
                      size: 18,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  if (isResponsibility)
                    Checkbox(
                      value: isChecked,
                      onChanged: (_) =>
                          controller.toggleResponsibility(resource.id),
                      visualDensity: VisualDensity.compact,
                    )
                  else
                    IconButton(
                      tooltip: isBookmarked
                          ? 'Remove bookmark'
                          : 'Bookmark this guide',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked
                            ? color
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () => controller.toggleBookmark(resource.id),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                resource.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                resource.shortDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (resource.tags.isNotEmpty)
                    Flexible(
                      child: Text(
                        resource.tags.take(2).join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const Spacer(),
                  Text(
                    isResponsibility
                        ? (isChecked ? 'Acknowledged' : 'Mark done')
                        : 'Read guide',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
