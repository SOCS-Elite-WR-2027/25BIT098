import '../models/awareness_resource.dart';

const List<AwarenessResource> kSeedResources = [
  // ---- DEFINITIONS ----
  AwarenessResource(
    id: 'def-awareness-tracker',
    type: ResourceType.definition,
    title: 'Awareness Tracker',
    shortDescription:
        'A structured log used to record, monitor, and review important obligations, policies, or personal awareness items over time.',
    fullContent:
        'An awareness tracker turns scattered notes and reminders into a single organized record. Each item carries a category, current status, priority, review date, and a timestamped history of updates so you can always see what changed and what still needs attention.',
    keyPoints: [
      'Centralizes definitions, rights, duties, and active records in one place.',
      'Keeps a clear trail of changes instead of overwriting past context.',
      'Produces an instant summary of progress whenever you need a status check.',
    ],
    tags: ['basics', 'core', 'getting started'],
    example:
        'Tracking an annual privacy orientation with its review date, owner, and status notes.',
  ),
  AwarenessResource(
    id: 'def-status-lifecycle',
    type: ResourceType.definition,
    title: 'Status Lifecycle',
    shortDescription:
        'The standard stages a record moves through: Not Started, In Progress, Needs Review, and Completed.',
    fullContent:
        'Using consistent statuses eliminates guesswork when scanning a long list of obligations. Every record begins as Not Started, moves to In Progress once work begins, pauses at Needs Review when verification or external feedback is needed, and finishes as Completed.',
    keyPoints: [
      'Not Started: Logged for visibility; no active steps taken yet.',
      'In Progress: Actively being worked on, learned, or documented.',
      'Needs Review: Requires verification, follow-up, or updated confirmation.',
      'Completed: Verified and closed, with history preserved for future audits.',
    ],
    tags: ['status', 'workflow'],
    example:
        'Moving "Emergency Contact Verification" from In Progress to Needs Review while awaiting confirmation.',
  ),
  AwarenessResource(
    id: 'def-review-cycle',
    type: ResourceType.definition,
    title: 'Review Cycle',
    shortDescription:
        'A recurring interval (weekly, monthly, or quarterly) for checking whether records are still current.',
    fullContent:
        'Awareness is not a one-time checkbox. A review cycle helps catch outdated documents, missed follow-ups, and overdue target dates before they become urgent problems. Even a short five-minute weekly check keeps your tracker dependable.',
    keyPoints: [
      'High-priority records benefit from weekly or bi-weekly checks.',
      'Routine policies and checklists can follow a monthly or quarterly cycle.',
      'Always log a short note when a review confirms no change is required.',
    ],
    tags: ['maintenance', 'cadence'],
    example:
        'Setting a target date 30 days ahead to re-confirm consent and communication preferences.',
  ),
  AwarenessResource(
    id: 'def-evidence-note',
    type: ResourceType.definition,
    title: 'Update Note & Evidence',
    shortDescription:
        'A brief timestamped entry explaining why a record changed, what was checked, or where proof is stored.',
    fullContent:
        'Future you—or anyone reviewing your summary—needs to know the reason behind a status change. Good update notes stay concise, factual, and date-stamped, referencing the relevant source or confirmation rather than vague reminders.',
    keyPoints: [
      'State what happened, who confirmed it, and the next action if any.',
      'Avoid storing passwords, ID numbers, or sensitive personal secrets.',
      'Keep history chronological so progress over time is easy to verify.',
    ],
    tags: ['documentation', 'audit'],
    example:
        'Completed reading handbook section 3.2; saved confirmation email reference #412.',
  ),
  AwarenessResource(
    id: 'def-priority-level',
    type: ResourceType.definition,
    title: 'Priority Level',
    shortDescription:
        'Indicates urgency and impact (Low, Medium, High) so you know which records deserve attention first.',
    fullContent:
        'When time is limited, priority levels prevent important deadlines from getting buried beneath minor tasks. Reserve High priority for time-sensitive or high-impact obligations, Medium for routine active items, and Low for long-term informational tracking.',
    keyPoints: [
      'High: Deadlines approaching, critical rights, or overdue items.',
      'Medium: Standard active tracking items with flexible timelines.',
      'Low: Optional references, future goals, or background awareness topics.',
    ],
    tags: ['planning', 'triage'],
    example:
        'Marking a required safety acknowledgement as High priority until it is completed.',
  ),

  // ---- RIGHTS ----
  AwarenessResource(
    id: 'right-clear-info',
    type: ResourceType.right,
    title: 'Right to Clear Information',
    shortDescription:
        'You have the right to receive essential terms, expectations, and policies in plain, understandable language.',
    fullContent:
        'Complex jargon should never block you from understanding what applies to you. Clear information means knowing what a policy requires, when it takes effect, who maintains it, and where to ask questions if anything feels ambiguous.',
    keyPoints: [
      'Request plain-language summaries when official text is overly technical.',
      'Confirm effective dates and scope before agreeing to changes.',
      'Keep key definitions bookmarked inside the Learn tab for quick reference.',
    ],
    tags: ['clarity', 'transparency'],
  ),
  AwarenessResource(
    id: 'right-timely-updates',
    type: ResourceType.right,
    title: 'Right to Timely Updates',
    shortDescription:
        'You have the right to be notified promptly when rules, deadlines, or the status of an active item changes.',
    fullContent:
        'Surprises erode trust and cause avoidable mistakes. When requirements shift, timelines move, or an issue progresses, stakeholders should provide clear notice with enough time to review and respond appropriately.',
    keyPoints: [
      'Track when you were notified and the new target date in your record.',
      'Flag stale items as Needs Review if expected updates are overdue.',
      'Preserve older notes so you can compare previous and updated expectations.',
    ],
    tags: ['communication', 'deadlines'],
  ),
  AwarenessResource(
    id: 'right-fair-review',
    type: ResourceType.right,
    title: 'Right to Fair Review',
    shortDescription:
        'You have the right to question inaccuracies, request clarification, and have records reviewed objectively.',
    fullContent:
        'If a tracker entry, assessment, or obligation looks incorrect or incomplete, you are entitled to request a fair re-evaluation. Presenting organized, timestamped notes makes any review faster, clearer, and more constructive.',
    keyPoints: [
      'Bring chronological update notes when requesting a status correction.',
      'Ask what specific criteria are needed to resolve a pending item.',
      'Record the review outcome and date once a decision is finalized.',
    ],
    tags: ['fairness', 'dispute'],
  ),
  AwarenessResource(
    id: 'right-access-records',
    type: ResourceType.right,
    title: 'Right to Access Your Records',
    shortDescription:
        'You have the right to inspect, organize, and retrieve a complete summary of your own awareness status at any time.',
    fullContent:
        'Your awareness history should remain visible and portable. Whether reviewing personal milestones or sharing a status report, you should be able to view all active records, past updates, and overall completion metrics without barriers.',
    keyPoints: [
      'Use Trackiva’s Summary tab to generate a clean plain-text status report.',
      'Keep records offline-accessible so you can check status anywhere.',
      'Verify that notes stay accurate whenever you review old records.',
    ],
    tags: ['access', 'portability'],
  ),
  AwarenessResource(
    id: 'right-raise-concerns',
    type: ResourceType.right,
    title: 'Right to Raise Concerns',
    shortDescription:
        'You have the right to speak up about gaps, unclear responsibilities, or unresolved risks without delay.',
    fullContent:
        'Healthy awareness systems encourage early reporting. When you notice a conflict, missing guidance, or an overdue obligation, logging the concern clearly and escalating through proper channels helps resolve issues before they grow.',
    keyPoints: [
      'Document factual observations and dates rather than assumptions.',
      'Use the Needs Review status to highlight items waiting on escalation.',
      'Track follow-up dates until the concern is clearly resolved.',
    ],
    tags: ['safety', 'escalation'],
  ),

  // ---- RESPONSIBILITIES ----
  AwarenessResource(
    id: 'resp-accurate-entries',
    type: ResourceType.responsibility,
    title: 'Keep Entries Accurate and Clear',
    shortDescription:
        'Write concise titles, choose the right category, and record honest status updates without guesswork.',
    fullContent:
        'An awareness tracker is only as reliable as the details inside it. Taking a few extra seconds to name records clearly and pick accurate categories makes filtering, reviewing, and summarizing effortless later.',
    keyPoints: [
      'Use action-oriented titles (e.g., "Confirm Data Retention Policy").',
      'Assign a realistic target date for items that require follow-up.',
      'Update descriptions when the scope of an item changes.',
    ],
    tags: ['accuracy', 'habits'],
  ),
  AwarenessResource(
    id: 'resp-regular-review',
    type: ResourceType.responsibility,
    title: 'Review Pending Items Regularly',
    shortDescription:
        'Check In Progress, Needs Review, and overdue records on a steady weekly or bi-weekly rhythm.',
    fullContent:
        'Unreviewed trackers quickly go stale. Set aside a few minutes each week to open the Overview and Tracker tabs, spot anything marked Needs Review or overdue, and log quick progress notes.',
    keyPoints: [
      'Prioritize High-priority and overdue entries first.',
      'Close completed items promptly so progress metrics stay trustworthy.',
      'Break stalled items into smaller, concrete next steps.',
    ],
    tags: ['consistency', 'review'],
  ),
  AwarenessResource(
    id: 'resp-protect-privacy',
    type: ResourceType.responsibility,
    title: 'Avoid Storing Sensitive Secrets',
    shortDescription:
        'Never enter passwords, bank numbers, private keys, or confidential third-party secrets into notes.',
    fullContent:
        'Summaries and trackers are meant for status awareness, not secret storage. Reference document IDs, ticket numbers, or folder names instead of pasting sensitive credentials or private personal data.',
    keyPoints: [
      'Reference external record codes instead of raw private values.',
      'Double-check exported plain-text summaries before sharing them.',
      'Keep notes professional, factual, and strictly necessary.',
    ],
    tags: ['privacy', 'security'],
  ),
  AwarenessResource(
    id: 'resp-verify-sources',
    type: ResourceType.responsibility,
    title: 'Verify Sources Before Closing',
    shortDescription:
        'Confirm authoritative guidance or feedback before switching an entry to Completed.',
    fullContent:
        'Marking an item Completed before verifying the source creates false confidence. Before closing a record, confirm the responsible owner, policy document, or official update and briefly note how you verified it.',
    keyPoints: [
      'Fill in the Owner / Source field on every important record.',
      'Log a verification note when transitioning to Completed.',
      'Use Needs Review whenever confirmation is still pending.',
    ],
    tags: ['verification', 'quality'],
  ),
  AwarenessResource(
    id: 'resp-document-changes',
    type: ResourceType.responsibility,
    title: 'Document Every Status Change',
    shortDescription:
        'Record brief context whenever moving an item between statuses so your timeline tells the whole story.',
    fullContent:
        'Consistent update notes turn a flat to-do list into a dependable awareness timeline. Weeks later, you can open any record and immediately understand when it started, why it paused, and how it was completed.',
    keyPoints: [
      'Mention blockers explicitly when moving to Needs Review.',
      'Keep notes to 1–2 clear sentences for quick scanning.',
      'Review the timeline before sharing a status summary.',
    ],
    tags: ['timeline', 'accountability'],
  ),

  // ---- GUIDANCE ----
  AwarenessResource(
    id: 'guide-start-5min',
    type: ResourceType.guidance,
    title: 'Where to Begin in 5 Minutes',
    shortDescription:
        'A simple starter path for first-time users who feel unsure how to organize an awareness tracker.',
    fullContent:
        'You do not need to track everything on day one. Start small with three core steps: read the essential definitions, pick three active responsibilities or policies that matter right now, and check your progress inside the Summary tab at the end of the week.',
    keyPoints: [
      'Step 1: Browse Definitions and bookmark the terms you want to remember.',
      'Step 2: Create 2–3 tracker records with clear titles, categories, and dates.',
      'Step 3: Check off at least two items on the Responsibilities checklist.',
      'Step 4: Open Summary to review your baseline completion percentage.',
    ],
    tags: ['beginner', 'quickstart'],
    example:
        'Start with one Rights check, one Policy review, and one Routine reminder.',
  ),
  AwarenessResource(
    id: 'guide-first-record',
    type: ResourceType.guidance,
    title: 'Writing a Strong Tracker Record',
    shortDescription:
        'Practical tips for choosing titles, categories, owners, priorities, and target dates that stay useful.',
    fullContent:
        'Strong records answer four questions at a glance: What is being tracked? Why does it matter? Who or which policy owns it? When should I check it next? Filling out these fields up front saves time on every future update.',
    keyPoints: [
      'Start titles with a clear noun or verb (e.g., "Review Data Rights FAQ").',
      'Pick the narrowest category so filtering works well as records grow.',
      'Set realistic target dates instead of leaving important items undated.',
    ],
    tags: ['records', 'best practices'],
  ),
  AwarenessResource(
    id: 'guide-choosing-status',
    type: ResourceType.guidance,
    title: 'Choosing the Right Status',
    shortDescription:
        'Quick decision guide to keep Not Started, In Progress, Needs Review, and Completed consistent.',
    fullContent:
        'Consistent status selection keeps your Overview KPIs accurate. If you have only logged the idea, choose Not Started. If you are actively reading or gathering details, choose In Progress. If you are waiting on confirmation or spotted a gap, choose Needs Review. Once verified and finished, choose Completed.',
    keyPoints: [
      'Avoid leaving stalled items in In Progress—move them to Needs Review.',
      'Completed records stay visible for reference and history.',
      'You can always reopen a Completed record if requirements change.',
    ],
    tags: ['status', 'workflow'],
  ),
  AwarenessResource(
    id: 'guide-weekly-review',
    type: ResourceType.guidance,
    title: 'Running a Weekly Awareness Review',
    shortDescription:
        'A repeatable 10-minute routine to keep records current, clear backlogs, and surface risks early.',
    fullContent:
        'Pick one calm time each week—such as Friday afternoon or Monday morning—to refresh your tracker. Open Overview to check overdue counts, update every Needs Review item, add notes to active records, and glance at your Summary completion trend.',
    keyPoints: [
      'Check overdue and High-priority records first.',
      'Log at least one note on any active item that moved forward.',
      'Close completed records and archive outdated assumptions via notes.',
    ],
    tags: ['routine', 'review'],
  ),
  AwarenessResource(
    id: 'guide-status-summary',
    type: ResourceType.guidance,
    title: 'Sharing a Clear Status Summary',
    shortDescription:
        'How to turn your tracked records and learning checklist into an easy-to-read snapshot.',
    fullContent:
        'Trackiva’s Summary tab compiles your live completion percentage, counts by status and category, overdue alerts, and responsibility checklist progress into one structured view. Use the Copy Report button whenever you need a quick plain-text status update for notes, emails, or meetings.',
    keyPoints: [
      'Verify pending Needs Review items before exporting a snapshot.',
      'Use the plain-text export for clean sharing without losing structure.',
      'Double-check notes to ensure no sensitive information is included.',
    ],
    tags: ['reporting', 'summary'],
  ),
];
