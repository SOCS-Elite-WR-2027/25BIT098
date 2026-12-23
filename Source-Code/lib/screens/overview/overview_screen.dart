import 'package:material_ui/material_ui.dart';

import '../../account_page.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/record_update.dart';
import '../../models/status_summary.dart';
import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/status_badge.dart';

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
    final summary = controller.summary;
    final recentUpdates = controller.recentUpdates(limit: 6);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Your Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountPage()),
              );
            },
          ),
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isWide = width >= 860;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _WelcomeBanner(),
                  const SizedBox(height: 20),
                  _KpiSection(summary: summary, width: width),
                  const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _ProgressCard(summary: summary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 6,
                          child: _CategoryBreakdownCard(summary: summary),
                        ),
                      ],
                    )
                  else ...[
                    _ProgressCard(summary: summary),
                    const SizedBox(height: 16),
                    _CategoryBreakdownCard(summary: summary),
                  ],
                  const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 320,
                          child: _QuickActionsCard(
                            onNavigateToTab: onNavigateToTab,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _RecentUpdatesCard(updates: recentUpdates),
                        ),
                      ],
                    )
                  else ...[
                    _QuickActionsCard(onNavigateToTab: onNavigateToTab),
                    const SizedBox(height: 16),
                    _RecentUpdatesCard(updates: recentUpdates),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimaryContainer;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.track_changes_rounded, color: foreground, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to ${AppConstants.appName}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppConstants.appTagline,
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
            const SizedBox(height: 12),
            Text(
              'Track awareness records, review progress at a glance, and keep '
              'your status history organized — offline and on this device.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foreground.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiSection extends StatelessWidget {
  final StatusSummary summary;
  final double width;

  const _KpiSection({required this.summary, required this.width});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final columns = width >= 820 ? 4 : (width >= 420 ? 2 : 1);
    const gap = 12.0;
    final cardWidth = (width - gap * (columns - 1)) / columns;

    final cards = [
      MetricCard(
        label: 'Total Records',
        value: '${summary.totalRecords}',
        subtitle: '${summary.totalUpdates} update notes',
        icon: Icons.folder_copy_outlined,
        accentColor: theme.colorScheme.primary,
      ),
      MetricCard(
        label: 'Completed',
        value: '${summary.completedCount}',
        subtitle: '${summary.completionPercent}% completion rate',
        icon: Icons.check_circle_outline_rounded,
        accentColor: AppColors.statusColor(
          RecordStatus.completed,
          dark: isDark,
        ),
      ),
      MetricCard(
        label: 'In Progress',
        value: '${summary.inProgressCount}',
        subtitle: summary.overdueCount > 0
            ? '${summary.overdueCount} overdue'
            : 'All on track',
        icon: Icons.autorenew_rounded,
        accentColor: AppColors.statusColor(
          RecordStatus.inProgress,
          dark: isDark,
        ),
      ),
      MetricCard(
        label: 'Needs Review',
        value: '${summary.needsReviewCount}',
        subtitle: '${summary.notStartedCount} not started',
        icon: Icons.rate_review_outlined,
        accentColor: AppColors.statusColor(
          RecordStatus.needsReview,
          dark: isDark,
        ),
      ),
    ];

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final card in cards)
          SizedBox(width: cardWidth, height: 164, child: card),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final StatusSummary summary;

  const _ProgressCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.donut_large_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Overall Progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (summary.overdueCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.statusContainerColor(
                        RecordStatus.needsReview,
                        dark: isDark,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${summary.overdueCount} overdue',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.statusColor(
                          RecordStatus.needsReview,
                          dark: isDark,
                        ),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ProgressRing(
                  progress: summary.completionRate,
                  size: 124,
                  strokeWidth: 11,
                  color: theme.colorScheme.primary,
                  centerLabel: '${summary.completionPercent}%',
                  centerSubLabel: 'complete',
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _StatusBreakdownRow(
                        label: RecordStatus.completed.label,
                        count: summary.completedCount,
                        color: AppColors.statusColor(
                          RecordStatus.completed,
                          dark: isDark,
                        ),
                      ),
                      _StatusBreakdownRow(
                        label: RecordStatus.inProgress.label,
                        count: summary.inProgressCount,
                        color: AppColors.statusColor(
                          RecordStatus.inProgress,
                          dark: isDark,
                        ),
                      ),
                      _StatusBreakdownRow(
                        label: RecordStatus.needsReview.label,
                        count: summary.needsReviewCount,
                        color: AppColors.statusColor(
                          RecordStatus.needsReview,
                          dark: isDark,
                        ),
                      ),
                      _StatusBreakdownRow(
                        label: RecordStatus.notStarted.label,
                        count: summary.notStartedCount,
                        color: AppColors.statusColor(
                          RecordStatus.notStarted,
                          dark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBreakdownRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusBreakdownRow({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$count',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  final StatusSummary summary;

  const _CategoryBreakdownCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Category Breakdown',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${summary.totalRecords} total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final category in RecordCategory.values)
              _CategoryBar(
                category: category,
                count: summary.countsByCategory[category] ?? 0,
                total: summary.totalRecords,
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final RecordCategory category;
  final int count;
  final int total;

  const _CategoryBar({
    required this.category,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = AppColors.categoryColor(category, dark: isDark);
    final fraction = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$count',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: color.withValues(alpha: isDark ? 0.18 : 0.12),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: fraction.clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: ColoredBox(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const _QuickActionsCard({required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Quick Actions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.checklist_rtl_rounded,
              title: 'Open Tracker',
              subtitle: 'Search and manage records',
              color: AppColors.categoryColor(
                RecordCategory.guidance,
                dark: theme.brightness == Brightness.dark,
              ),
              onTap: () => onNavigateToTab(1),
            ),
            const SizedBox(height: 8),
            _ActionTile(
              icon: Icons.menu_book_rounded,
              title: 'Learn Hub',
              subtitle: 'Definitions, rights, responsibilities',
              color: AppColors.categoryColor(
                RecordCategory.responsibility,
                dark: theme.brightness == Brightness.dark,
              ),
              onTap: () => onNavigateToTab(2),
            ),
            const SizedBox(height: 8),
            _ActionTile(
              icon: Icons.analytics_rounded,
              title: 'Status Summary',
              subtitle: 'View and copy your report',
              color: AppColors.categoryColor(
                RecordCategory.rights,
                dark: theme.brightness == Brightness.dark,
              ),
              onTap: () => onNavigateToTab(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: color.withValues(alpha: isDark ? 0.14 : 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentUpdatesCard extends StatelessWidget {
  final List<({TrackerRecord record, RecordUpdate update})> updates;

  const _RecentUpdatesCard({required this.updates});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recent Updates',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${updates.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (updates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No updates yet. Activity from tracker records will appear here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              for (var i = 0; i < updates.length; i++) ...[
                _UpdateItem(
                  record: updates[i].record,
                  update: updates[i].update,
                ),
                if (i < updates.length - 1) const Divider(height: 24),
              ],
          ],
        ),
      ),
    );
  }
}

class _UpdateItem extends StatelessWidget {
  final TrackerRecord record;
  final RecordUpdate update;

  const _UpdateItem({required this.record, required this.update});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = AppColors.categoryColor(record.category, dark: isDark);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.2 : 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(_categoryIcon(record.category), size: 18, color: color),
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
                update.note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (update.newStatus != null)
                    StatusBadge(status: update.newStatus!, compact: true),
                  Text(
                    '${record.category.label} • ${DateFormatter.relative(update.timestamp)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
