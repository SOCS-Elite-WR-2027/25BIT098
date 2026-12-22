import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/record_update.dart';
import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/status_badge.dart';
import 'record_form_screen.dart';

class RecordDetailScreen extends StatefulWidget {
  final TrackivaController controller;
  final String recordId;

  const RecordDetailScreen({
    super.key,
    required this.controller,
    required this.recordId,
  });

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  final TextEditingController _noteController = TextEditingController();
  RecordStatus? _selectedStatus;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _quickStatus(TrackerRecord record, RecordStatus status) async {
    if (status == record.status) return;
    await widget.controller.addUpdateNote(
      record.id,
      note: '',
      newStatus: status,
    );
    if (mounted) {
      setState(() => _selectedStatus = null);
    }
  }

  Future<void> _submitUpdate(TrackerRecord record) async {
    final note = _noteController.text.trim();
    final targetStatus = _selectedStatus ?? record.status;
    if (note.isEmpty && targetStatus == record.status) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a note or choose a new status first.'),
        ),
      );
      return;
    }
    await widget.controller.addUpdateNote(
      record.id,
      note: note,
      newStatus: targetStatus,
    );
    _noteController.clear();
    if (mounted) {
      setState(() => _selectedStatus = null);
    }
  }

  void _openEdit(TrackerRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          controller: widget.controller,
          existingRecord: record,
        ),
      ),
    );
  }

  Future<void> _delete(TrackerRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text(
          '"${record.title}" and its update history will be permanently '
          'removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.controller.deleteRecord(record.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final record = widget.controller.findRecord(widget.recordId);
        if (record == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Record Details')),
            body: const Center(
              child: Text('This record is no longer available.'),
            ),
          );
        }
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Record Details'),
            actions: [
              IconButton(
                tooltip: 'Edit record',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _openEdit(record),
              ),
              IconButton(
                tooltip: 'Delete record',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _delete(record),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderCard(record: record),
                  const SizedBox(height: 14),
                  _QuickStatusCard(
                    record: record,
                    onStatusSelected: (status) => _quickStatus(record, status),
                  ),
                  const SizedBox(height: 14),
                  _NoteComposerCard(
                    record: record,
                    noteController: _noteController,
                    selectedStatus: _selectedStatus ?? record.status,
                    onStatusChanged: (status) =>
                        setState(() => _selectedStatus = status),
                    onSubmit: () => _submitUpdate(record),
                  ),
                  const SizedBox(height: 14),
                  _HistoryCard(updates: record.updates.reversed.toList()),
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

class _HeaderCard extends StatelessWidget {
  final TrackerRecord record;

  const _HeaderCard({required this.record});

  IconData get _categoryIcon {
    switch (record.category) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = AppColors.categoryColor(record.category, dark: isDark);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_categoryIcon, size: 22, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        record.summary.isEmpty
                            ? 'No description added yet.'
                            : record.summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(status: record.status),
                PriorityBadge(priority: record.priority),
                CategoryChipLabel(category: record.category),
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
              ],
            ),
            const SizedBox(height: 14),
            Divider(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                _MetaItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Owner / Source',
                  value: record.ownerOrSource.isEmpty
                      ? 'Unassigned'
                      : record.ownerOrSource,
                ),
                _MetaItem(
                  icon: Icons.event_outlined,
                  label: 'Target date',
                  value: record.targetDate == null
                      ? 'Not set'
                      : DateFormatter.shortDate(record.targetDate!),
                  highlight: record.isOverdue,
                ),
                _MetaItem(
                  icon: Icons.history_rounded,
                  label: 'Last updated',
                  value: DateFormatter.relative(record.updatedAt),
                ),
                _MetaItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Created',
                  value: DateFormatter.shortDate(record.createdAt),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = highlight
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: highlight ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickStatusCard extends StatelessWidget {
  final TrackerRecord record;
  final ValueChanged<RecordStatus> onStatusSelected;

  const _QuickStatusCard({
    required this.record,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                  'Quick Status Update',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Tap a status to log the change immediately with a timestamp.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in RecordStatus.values)
                  ChoiceChip(
                    selected: record.status == status,
                    showCheckmark: false,
                    avatar: Icon(
                      Icons.circle,
                      size: 10,
                      color: AppColors.statusColor(status, dark: isDark),
                    ),
                    label: Text(status.label),
                    onSelected: (_) => onStatusSelected(status),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteComposerCard extends StatelessWidget {
  final TrackerRecord record;
  final TextEditingController noteController;
  final RecordStatus selectedStatus;
  final ValueChanged<RecordStatus> onStatusChanged;
  final VoidCallback onSubmit;

  const _NoteComposerCard({
    required this.record,
    required this.noteController,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Add Update Note',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'What changed, who confirmed it, or what is next?',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Status after update',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<RecordStatus>(
                        value: selectedStatus,
                        isDense: true,
                        isExpanded: true,
                        items: [
                          for (final status in RecordStatus.values)
                            DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) onStatusChanged(value);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: onSubmit,
                  icon: const Icon(Icons.add_comment_outlined, size: 18),
                  label: const Text('Add Update'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final List<RecordUpdate> updates;

  const _HistoryCard({required this.updates});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                    'Update History',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${updates.length} ${updates.length == 1 ? 'entry' : 'entries'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (updates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No updates recorded yet. Use the composer above to log the first note.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var i = 0; i < updates.length; i++)
                _TimelineItem(
                  update: updates[i],
                  isLatest: i == 0,
                  isLast: i == updates.length - 1,
                ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final RecordUpdate update;
  final bool isLatest;
  final bool isLast;

  const _TimelineItem({
    required this.update,
    required this.isLatest,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = isLatest
        ? theme.colorScheme.primary
        : theme.colorScheme.outline;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Column(
            children: [
              const SizedBox(height: 5),
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 58,
                  margin: const EdgeInsets.only(top: 4),
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.6,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      DateFormatter.dateTime(update.timestamp),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      DateFormatter.relative(update.timestamp),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (update.newStatus != null)
                      StatusBadge(status: update.newStatus!, compact: true),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  update.note,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                if (update.isStatusChange) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Status: ${update.previousStatus!.label} → ${update.newStatus!.label}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
