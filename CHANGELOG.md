# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6e3c515] - 2026-12-23 11:08:52 IST

- **Progression**: `037ebbd` --> `6e3c515`
- **Old Commit Hash**: `037ebbd`
- **New Commit Hash**: `6e3c515`
- **Timestamp (IST)**: `2026-12-23 11:08:52 IST`
- **Commit Message**: `Login page`

### Progression Summary
Added an offline-first Material 3 login screen with email/password validation and a password visibility toggle.
Implemented local mock sign-in with a Remember me session persisted through shared_preferences and a confirmed Sign Out action in Summary.
Updated app routing to open on login unless a remembered session exists, and refreshed widget tests to sign in before home coverage.
Verified flutter analyze is clean and all 40 widget tests pass.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
No keylogger session was recorded or fabricated for this checkpoint.
Committed the login screen, session persistence, routing updates, and tests without keylog data.

---

## [5169025] - 2026-12-22 12:41:42 IST

- **Progression**: `0341f19` --> `8f6f2fc` --> `5169025`
- **Old Commit Hash**: `0341f19`
- **New Commit Hash**: `5169025`
- **Timestamp (IST)**: `2026-12-22 12:41:42 IST`
- **Commit Message**: `feat(summary): build M6 status report with export, theme, and demo reset`

### Progression Summary
- Built the M6 Summary screen with a completion snapshot, status, category, and priority breakdowns, and learning progress.
- Added a retrievable plain-text report preview with copy-to-clipboard, a theme mode selector, and a confirmed demo data reset.
- Added five summary widget tests covering rendering, clipboard copy, theme switching, reset, and the empty state.
- Verified flutter analyze clean and all 34 tests passing; captured 06-summary-report.png in Chrome.

### Keylogger Report
- No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
- No keylogger session was recorded or fabricated for this checkpoint.
- Committed M6 summary screen, tests, and screenshot without keylog data.

---

## [0341f19] - 2026-12-22 12:03:10 IST

- **Progression**: `65b4cae` --> `6bf4b1e` --> `0341f19`
- **Old Commit Hash**: `65b4cae`
- **New Commit Hash**: `0341f19`
- **Timestamp (IST)**: `2026-12-22 12:03:10 IST`
- **Commit Message**: `feat(detail): build M5 record detail with quick status updates and timeline`

### Progression Summary
- Built M5 RecordDetailScreen with record metadata, quick status chips, an update note composer, and a chronological update timeline.
- Wired tracker cards to open the detail view and added edit and confirmed delete actions that refresh the tracker list.
- Added seven detail widget tests and updated the tracker edit test for the new detail-first flow.
- Verified flutter analyze clean and all 29 tests passing; captured 05-record-detail.png in Chrome.

### Keylogger Report
- No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
- No keylogger session was recorded or fabricated for this checkpoint.
- Committed M5 record detail, tests, and screenshot without keylog data.

---

## [65b4cae] - 2026-12-22 11:31:50 IST

- **Progression**: `dc8b545` --> `a2f9586` --> `65b4cae`
- **Old Commit Hash**: `dc8b545`
- **New Commit Hash**: `65b4cae`
- **Timestamp (IST)**: `2026-12-22 11:31:50 IST`
- **Commit Message**: `feat(tracker): build M4 awareness tracker list, filters, and record form`

### Progression Summary
- Built the M4 tracker list with keyword search, status and category filter chips, sort menu, record cards, and an empty state.
- Implemented RecordFormScreen for create, edit, and confirmed delete with validation, priority selector, and target date picker.
- Added eight tracker widget tests covering listing, search, filters, sorting, create, validation, edit, and delete.
- Verified flutter analyze clean and all 22 tests passing; captured 04-tracker-list.png in Chrome.

### Keylogger Report
- No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
- No keylogger session was recorded or fabricated for this checkpoint.
- Committed M4 tracker list, form, tests, and screenshot without keylog data.

---

## [dc8b545] - 2026-12-22 11:00:51 IST

- **Progression**: `4158835` --> `5a72b70` --> `dc8b545`
- **Old Commit Hash**: `4158835`
- **New Commit Hash**: `dc8b545`
- **Timestamp (IST)**: `2026-12-22 11:00:51 IST`
- **Commit Message**: `feat(learn): build M3 learn hub with search, checklist, and guide detail`

### Progression Summary
- Built the M3 Learn Hub with header stats, keyword search, type filters, and four grouped resource sections.
- Added the interactive responsibilities checklist and bookmark controls wired to TrackivaController persistence.
- Implemented GuideDetailScreen with full content, key points, examples, and a prefilled tracker record shortcut.
- Added six widget tests; flutter analyze is clean, all 14 tests pass, and 03-learn-hub.png was captured in Chrome.

### Keylogger Report
- No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
- No keylogger session was recorded or fabricated for this checkpoint.
- Committed M3 Learn hub, tests, and screenshot without keylog data.

---

## [4158835] - 2026-12-22 10:42:35 IST

- **Progression**: `4572692` --> `4158835`
- **Old Commit Hash**: `4572692`
- **New Commit Hash**: `4158835`
- **Timestamp (IST)**: `2026-12-22 10:42:35 IST`
- **Commit Message**: `feat(overview): build M2 overview dashboard with KPIs and activity feed`

### Progression Summary
- Implemented M2 Overview dashboard with live KPI cards, progress ring, category breakdown bars, quick actions, and recent updates feed.
- Added responsive wide/narrow layouts and overview widget tests covering rendering, metric refresh, and navigation.
- Captured real Chrome screenshot at assets/screenshots/02-overview-dashboard.png.
- Verified flutter analyze clean and flutter test passing with 8 tests.

### Keylogger Report
- No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
- No keylogger session was recorded or fabricated for this checkpoint.
- Committed M2 dashboard, tests, and screenshot without keylog data.

---

## [2bbd485] - 2026-12-21 15:12:14 IST

- **Progression**: `0bc95d4` --> `2bbd485`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `2bbd485`
- **Timestamp (IST)**: `2026-12-21 15:12:14 IST`
- **Commit Message**: `docs(plan): add Trackiva implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md defining Trackiva's goal, offline-first data model, and Material 3 theme.
Outlined four bottom-navigation tabs (Overview, Tracker, Learn, Summary) plus three secondary screens.
Mapped six incremental milestones (M1-M6) to Chrome screenshots and flutter analyze/test checks.
Documented target folder layout under Source-Code/lib/ and noted the unrelated origin/main history.

### Keylogger Report
No .log file exists in setup/keylogger/Windows/logs/ (directory contains only .gitkeep).
No keylogger session was recorded or fabricated for this checkpoint.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
