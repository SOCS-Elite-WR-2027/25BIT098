import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/tracker_record.dart';
import '../../state/trackiva_controller.dart';
import '../../widgets/responsive_body.dart';

class RecordFormScreen extends StatefulWidget {
  final TrackivaController controller;
  final TrackerRecord? existingRecord;
  final String? initialTitle;
  final RecordCategory? initialCategory;
  final String? initialSummary;

  const RecordFormScreen({
    super.key,
    required this.controller,
    this.existingRecord,
    this.initialTitle,
    this.initialCategory,
    this.initialSummary,
  });

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _summaryController;
  late final TextEditingController _ownerController;
  late final TextEditingController _noteController;

  late RecordCategory _category;
  late RecordStatus _status;
  late RecordPriority _priority;
  DateTime? _targetDate;
  bool _saving = false;

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.existingRecord;
    _titleController = TextEditingController(
      text: record?.title ?? widget.initialTitle ?? '',
    );
    _summaryController = TextEditingController(
      text: record?.summary ?? widget.initialSummary ?? '',
    );
    _ownerController = TextEditingController(
      text: record?.ownerOrSource ?? '',
    );
    _noteController = TextEditingController();
    _category =
        record?.category ?? widget.initialCategory ?? RecordCategory.general;
    _status = record?.status ?? RecordStatus.notStarted;
    _priority = record?.priority ?? RecordPriority.medium;
    _targetDate = record?.targetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _ownerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
      helpText: 'Select target or review date',
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    if (_isEditing) {
      await widget.controller.updateRecord(
        widget.existingRecord!.id,
        title: _titleController.text,
        category: _category,
        status: _status,
        priority: _priority,
        summary: _summaryController.text,
        ownerOrSource: _ownerController.text,
        targetDate: _targetDate,
        clearTargetDate: _targetDate == null,
      );
    } else {
      await widget.controller.addRecord(
        title: _titleController.text,
        category: _category,
        status: _status,
        priority: _priority,
        summary: _summaryController.text,
        ownerOrSource: _ownerController.text,
        targetDate: _targetDate,
        initialNote: _noteController.text,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text(
          '"${widget.existingRecord!.title}" and its update history will be '
          'permanently removed.',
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

    await widget.controller.deleteRecord(widget.existingRecord!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Record' : 'New Record'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete record',
              icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  maxLength: 90,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Confirm Data Retention Policy',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    if (value.trim().length < 3) {
                      return 'Title is too short';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 560;
                    final category = DropdownButtonFormField<RecordCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: [
                        for (final value in RecordCategory.values)
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    );
                    final status = DropdownButtonFormField<RecordStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: [
                        for (final value in RecordStatus.values)
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _status = value);
                      },
                    );
                    if (!wide) {
                      return Column(
                        children: [
                          category,
                          const SizedBox(height: 12),
                          status,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: category),
                        const SizedBox(width: 12),
                        Expanded(child: status),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Priority',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<RecordPriority>(
                  segments: [
                    for (final value in RecordPriority.values)
                      ButtonSegment(
                        value: value,
                        label: Text(value.label),
                        icon: Icon(_priorityIcon(value), size: 16),
                      ),
                  ],
                  selected: {_priority},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    setState(() => _priority = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _summaryController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Description / Notes',
                    hintText: 'What should stay visible about this item?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ownerController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Owner / Source',
                    hintText: 'Person, policy, or document',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTargetDate,
                        icon: const Icon(Icons.event_outlined),
                        label: Text(
                          _targetDate == null
                              ? 'Set target date'
                              : DateFormatter.shortDate(_targetDate!),
                        ),
                      ),
                    ),
                    if (_targetDate != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Clear target date',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _targetDate = null),
                      ),
                    ],
                  ],
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Initial note (optional)',
                      hintText: 'Why are you adding this record?',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (_isEditing) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          onPressed: _saving ? null : _delete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(_isEditing ? 'Save Changes' : 'Create Record'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _priorityIcon(RecordPriority priority) {
    switch (priority) {
      case RecordPriority.low:
        return Icons.arrow_downward_rounded;
      case RecordPriority.medium:
        return Icons.drag_handle_rounded;
      case RecordPriority.high:
        return Icons.priority_high_rounded;
    }
  }
}
