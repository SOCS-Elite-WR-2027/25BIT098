import '../models/record_update.dart';
import '../models/tracker_record.dart';

List<TrackerRecord> buildSeedRecords({DateTime? now}) {
  final ref = now ?? DateTime.now();

  return [
    TrackerRecord(
      id: 'rec-privacy-notice',
      title: 'Review Data Privacy Notice',
      category: RecordCategory.rights,
      status: RecordStatus.completed,
      priority: RecordPriority.high,
      summary:
          'Verified what personal information is collected, retention timelines, and how to submit access or correction requests.',
      ownerOrSource: 'Policy Handbook v2.4',
      targetDate: ref.subtract(const Duration(days: 3)),
      createdAt: ref.subtract(const Duration(days: 14)),
      updatedAt: ref.subtract(const Duration(days: 4)),
      updates: [
        RecordUpdate(
          id: 'upd-1',
          timestamp: ref.subtract(const Duration(days: 14)),
          note: 'Created baseline record to review updated privacy notice.',
          newStatus: RecordStatus.notStarted,
        ),
        RecordUpdate(
          id: 'upd-2',
          timestamp: ref.subtract(const Duration(days: 8)),
          note: 'Read sections 1–3 covering collection scope and consent options.',
          previousStatus: RecordStatus.notStarted,
          newStatus: RecordStatus.inProgress,
        ),
        RecordUpdate(
          id: 'upd-3',
          timestamp: ref.subtract(const Duration(days: 4)),
          note: 'Confirmed contact channel for data access requests; marked completed.',
          previousStatus: RecordStatus.inProgress,
          newStatus: RecordStatus.completed,
        ),
      ],
    ),
    TrackerRecord(
      id: 'rec-core-definitions',
      title: 'Document Core Awareness Definitions',
      category: RecordCategory.definition,
      status: RecordStatus.completed,
      priority: RecordPriority.medium,
      summary:
          'Summarized essential awareness terms (lifecycle, review cycle, evidence note) for quick onboarding reference.',
      ownerOrSource: 'Trackiva Learn Hub',
      targetDate: ref.subtract(const Duration(days: 1)),
      createdAt: ref.subtract(const Duration(days: 10)),
      updatedAt: ref.subtract(const Duration(days: 2)),
      updates: [
        RecordUpdate(
          id: 'upd-4',
          timestamp: ref.subtract(const Duration(days: 10)),
          note: 'Logged initial glossary checklist for first-time learners.',
          newStatus: RecordStatus.inProgress,
        ),
        RecordUpdate(
          id: 'upd-5',
          timestamp: ref.subtract(const Duration(days: 2)),
          note: 'All five core definitions reviewed and bookmarked.',
          previousStatus: RecordStatus.inProgress,
          newStatus: RecordStatus.completed,
        ),
      ],
    ),
    TrackerRecord(
      id: 'rec-weekly-audit',
      title: 'Set Up Weekly Awareness Check-In',
      category: RecordCategory.responsibility,
      status: RecordStatus.inProgress,
      priority: RecordPriority.high,
      summary:
          'Establish a recurring Friday review routine to keep active records, notes, and overdue dates up to date.',
      ownerOrSource: 'Personal Workflow',
      targetDate: ref.add(const Duration(days: 4)),
      createdAt: ref.subtract(const Duration(days: 7)),
      updatedAt: ref.subtract(const Duration(hours: 18)),
      updates: [
        RecordUpdate(
          id: 'upd-6',
          timestamp: ref.subtract(const Duration(days: 7)),
          note: 'Defined 10-minute Friday review checklist scope.',
          newStatus: RecordStatus.inProgress,
        ),
        RecordUpdate(
          id: 'upd-7',
          timestamp: ref.subtract(const Duration(hours: 18)),
          note: 'Completed first trial walkthrough; drafting reminder cadence.',
        ),
      ],
    ),
    TrackerRecord(
      id: 'rec-escalation-channel',
      title: 'Verify Issue Escalation Contacts',
      category: RecordCategory.guidance,
      status: RecordStatus.needsReview,
      priority: RecordPriority.high,
      summary:
          'Confirm current support emails and response windows for raising unresolved concerns or requesting fair review.',
      ownerOrSource: 'Support Directory',
      targetDate: ref.subtract(const Duration(days: 2)),
      createdAt: ref.subtract(const Duration(days: 12)),
      updatedAt: ref.subtract(const Duration(days: 1)),
      updates: [
        RecordUpdate(
          id: 'upd-8',
          timestamp: ref.subtract(const Duration(days: 12)),
          note: 'Added escalation contact list from onboarding guide.',
          newStatus: RecordStatus.inProgress,
        ),
        RecordUpdate(
          id: 'upd-9',
          timestamp: ref.subtract(const Duration(days: 1)),
          note: 'One contact address bounced; flagged for review with updated directory.',
          previousStatus: RecordStatus.inProgress,
          newStatus: RecordStatus.needsReview,
        ),
      ],
    ),
    TrackerRecord(
      id: 'rec-accessibility-rights',
      title: 'Review Accessibility & Support Rights',
      category: RecordCategory.rights,
      status: RecordStatus.inProgress,
      priority: RecordPriority.medium,
      summary:
          'Outline available plain-language resources, accommodations, and timelines for fair review requests.',
      ownerOrSource: 'Participant Charter',
      targetDate: ref.add(const Duration(days: 9)),
      createdAt: ref.subtract(const Duration(days: 5)),
      updatedAt: ref.subtract(const Duration(days: 1)),
      updates: [
        RecordUpdate(
          id: 'upd-10',
          timestamp: ref.subtract(const Duration(days: 5)),
          note: 'Started reading participant charter summary.',
          newStatus: RecordStatus.inProgress,
        ),
      ],
    ),
    TrackerRecord(
      id: 'rec-quarterly-summary',
      title: 'Prepare Quarterly Status Snapshot',
      category: RecordCategory.general,
      status: RecordStatus.notStarted,
      priority: RecordPriority.low,
      summary:
          'Compile completed milestones, pending review items, and checklist progress using Trackiva’s Summary export.',
      ownerOrSource: 'Trackiva Summary',
      targetDate: ref.add(const Duration(days: 21)),
      createdAt: ref.subtract(const Duration(days: 2)),
      updatedAt: ref.subtract(const Duration(days: 2)),
      updates: [
        RecordUpdate(
          id: 'upd-11',
          timestamp: ref.subtract(const Duration(days: 2)),
          note: 'Scheduled ahead of end-of-quarter status review.',
          newStatus: RecordStatus.notStarted,
        ),
      ],
    ),
  ];
}
