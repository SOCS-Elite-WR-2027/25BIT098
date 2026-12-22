import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/status_badge.dart';
import 'record_detail_screen.dart';
import 'record_form_screen.dart';

enum _SortOption {
  recentlyUpdated('Recently updated'),
  priority('Priority'),
  title('Title A-Z'),
  targetDate('Target date');

  final String label;
  const _SortOption(this.label);
}

class TrackerScreen extends StatefulWidget {
  final TrackivaController controller;

  const TrackerScreen({super.key, required this.controller});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  RecordStatus? _statusFilter;
  RecordCategory? _categoryFilter;
  _SortOption _sort = _SortOption.recentlyUpdated;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TrackerRecord> get _visibleRecords {
    final query = _query.trim().toLowerCase();
    final records = widget.controller.records.where((record) {
      if (_statusFilter != null && record.status != _statusFilter) return false;
      if (_categoryFilter != null && record.category != _categoryFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final haystack = [
        record.title,
        record.summary,
        record.ownerOrSource,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    switch (_sort) {
      case _SortOption.recentlyUpdated:
        records.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case _SortOption.priority:
        records.sort((a, b) {
          final byPriority = b.priority.index.compareTo(a.priority.index);
          if (byPriority != 0) return byPriority;
          return b.updatedAt.compareTo(a.updatedAt);
        });
      case _SortOption.title:
        records.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case _SortOption.targetDate:
        records.sort((a, b) {
          if (a.targetDate == null && b.targetDate == null) return 0;
          if (a.targetDate == null) return 1;
          if (b.targetDate == null) return -1;
          return a.targetDate!.compareTo(b.targetDate!);
        });
    }
    return records;
  }

  void _openCreate() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(controller: widget.controller),
      ),
    );
  }

  void _openDetail(TrackerRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordDetailScreen(
          controller: widget.controller,
          recordId: record.id,
        ),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _statusFilter = null;
      _categoryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allRecords = widget.controller.records;
    final records = _visibleRecords;
    final hasFilters =
        _query.isNotEmpty || _statusFilter != null || _categoryFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Awareness Tracker'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${records.length} / ${allRecords.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Record'),
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search records, notes, or sources...',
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Any status',
                      icon: Icons.filter_alt_outlined,
                      selected: _statusFilter == null,
                      onTap: () => setState(() => _statusFilter = null),
                    ),
                    for (final status in RecordStatus.values) ...[
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: status.label,
                        icon: Icons.circle,
                        iconColor: AppColors.statusColor(
                          status,
                          dark: theme.brightness == Brightness.dark,
                        ),
                        selected: _statusFilter == status,
                        onTap: () => setState(() => _statusFilter = status),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All categories',
                      icon: Icons.apps_rounded,
                      selected: _categoryFilter == null,
                      onTap: () => setState(() => _categoryFilter = null),
                    ),
                    for (final category in RecordCategory.values) ...[
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: category.label,
                        icon: _categoryIcon(category),
                        iconColor: AppColors.categoryColor(
                          category,
                          dark: theme.brightness == Brightness.dark,
                        ),
                        selected: _categoryFilter == category,
                        onTap: () => setState(() => _categoryFilter = category),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Showing ${records.length} of ${allRecords.length} records',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasFilters)
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: const Text('Reset'),
                    ),
                  PopupMenuButton<_SortOption>(
                    tooltip: 'Sort records',
                    initialValue: _sort,
                    onSelected: (value) => setState(() => _sort = value),
                    itemBuilder: (context) => [
                      for (final option in _SortOption.values)
                        PopupMenuItem(
                          value: option,
                          child: Row(
                            children: [
                              if (option == _sort)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                )
                              else
                                const SizedBox(width: 24),
                              Text(option.label),
                            ],
                          ),
                        ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sort_rounded, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            _sort.label,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (records.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: allRecords.isEmpty
                      ? 'No records yet'
                      : 'No records match your filters',
                  message: allRecords.isEmpty
                      ? 'Create your first awareness record to start tracking status.'
                      : 'Try a different keyword or reset the status and category filters.',
                  actionLabel: hasFilters
                      ? 'Reset filters'
                      : 'New Record',
                  onAction: hasFilters ? _clearFilters : _openCreate,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 760 ? 2 : 1;
                    const gap = 12.0;
                    final cardWidth =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final record in records)
                          SizedBox(
                            width: cardWidth,
                            child: _RecordCard(
                              record: record,
                              onTap: () => _openDetail(record),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 88),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(RecordCategory category) {
    switch (category) {
      case RecordCategory.definition:
        return Icons.menu_book_outlined;
      case RecordCategory.rights:
        return Icons.verified_user_outlined;
      case RecordCategory.responsibility:
        return Icons.task_alt_rounded;
      case RecordCategory.guidance:
        return Icons.explore_outlined;
      case RecordCategory.general:
        return Icons.notes_rounded;
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? iconColor;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    this.iconColor,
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
        size: icon == Icons.circle ? 10 : 16,
        color: selected
            ? theme.colorScheme.onSecondaryContainer
            : (iconColor ?? theme.colorScheme.onSurfaceVariant),
      ),
      label: Text(label),
      onSelected: (_) => onTap(),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final TrackerRecord record;
  final VoidCallback onTap;

  const _RecordCard({required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoryColor = AppColors.categoryColor(record.category, dark: isDark);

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
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(
                        alpha: isDark ? 0.2 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      _categoryIcon(record.category),
                      size: 18,
                      color: categoryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          record.summary.isEmpty
                              ? 'No description added yet.'
                              : record.summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(status: record.status, compact: true),
                  PriorityBadge(priority: record.priority),
                  if (record.isOverdue)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Overdue',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  CategoryChipLabel(category: record.category),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      record.ownerOrSource.isEmpty
                          ? 'Unassigned'
                          : record.ownerOrSource,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: record.isOverdue
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    record.targetDate == null
                        ? DateFormatter.relative(record.updatedAt)
                        : DateFormatter.shortDate(record.targetDate!),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: record.isOverdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: record.isOverdue
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(RecordCategory category) {
    switch (category) {
      case RecordCategory.definition:
        return Icons.menu_book_outlined;
      case RecordCategory.rights:
        return Icons.verified_user_outlined;
      case RecordCategory.responsibility:
        return Icons.task_alt_rounded;
      case RecordCategory.guidance:
        return Icons.explore_outlined;
      case RecordCategory.general:
        return Icons.notes_rounded;
    }
  }
}
