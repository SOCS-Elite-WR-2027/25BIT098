# Trackiva

Trackiva is an offline-first Flutter awareness tracker app (Android + Web preview) built with Material 3 light and dark themes. It combines a structured awareness resource hub — definitions, rights, responsibilities, and guidance — with a personal tracker for recording, updating, and summarizing awareness items over time.

## Features

- **Overview dashboard** — KPI cards, overall completion ring, category breakdown, quick actions, and a recent activity feed.
- **Awareness tracker** — searchable, filterable, and sortable record list with status badges and priority indicators.
- **Learn hub** — structured Definitions, Rights, Responsibilities checklist, and Guidance roadmap with bookmarks and guide detail views.
- **Record detail** — quick status updates, timestamped notes, chronological history, edit, and delete.
- **Summary report** — retrievable current-status report, visual breakdowns, copyable plain-text export, theme mode selector, and demo data reset.
- **Offline-first storage** — all records, checklists, bookmarks, and theme preference persist locally via `shared_preferences` (no account or network required).

## Screenshots

| Overview | Learn Hub | Tracker |
|---|---|---|
| ![Overview dashboard](assets/screenshots/02-overview-dashboard.png) | ![Learn hub](assets/screenshots/03-learn-hub.png) | ![Tracker list](assets/screenshots/04-tracker-list.png) |

| Record Detail | Summary Report |
|---|---|
| ![Record detail](assets/screenshots/05-record-detail.png) | ![Summary report](assets/screenshots/06-summary-report.png) |

## Tech Stack

- Flutter (Dart) with Material 3
- Platforms: Android, Web (Chrome preview)
- State: `ChangeNotifier` controller (`TrackivaController`)
- Storage: `shared_preferences` with versioned JSON payloads
- Tests: `flutter_test` widget and unit tests

## Project Structure

```text
.
├── Source-Code/          # Flutter application
│   ├── lib/
│   │   ├── core/         # Constants, theme, date utilities
│   │   ├── models/       # TrackerRecord, RecordUpdate, AwarenessResource, StatusSummary
│   │   ├── data/         # LocalStorageService, seed records and resources
│   │   ├── state/        # TrackivaController
│   │   ├── widgets/      # Shared UI components
│   │   └── screens/      # Overview, Tracker, Learn, Summary
│   ├── test/             # Widget and unit tests
│   └── pubspec.yaml
├── assets/screenshots/   # Milestone screenshots
├── apk/                  # Release artifacts (binaries not committed)
├── setup/                # Agent tooling, skills, keylogger
├── IMPLEMENTATION_PLAN.md
└── CHANGELOG.md
```

## Getting Started

### Prerequisites

- Flutter SDK 3.x (with Dart)
- Chrome (for web preview) and/or Android SDK for Android builds

### Run locally

```bash
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

For Android:

```bash
cd Source-Code
flutter run -d android
```

### Verify

```bash
cd Source-Code
flutter analyze
flutter test
```

### Build release artifacts

```bash
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

## Data & Persistence

Local storage keys:

- `trackiva_records_v1` — tracker records and their update history
- `trackiva_checked_resp_v1` — responsibility checklist state
- `trackiva_bookmarks_v1` — bookmarked awareness resources
- `trackiva_theme_mode_v1` — selected theme mode

On first launch, curated awareness resources and starter tracker records are seeded when storage is empty.

## Documentation

- [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md) — full product plan, data model, and milestones
- [`CHANGELOG.md`](CHANGELOG.md) — commit-by-commit progression record
- [`setup/README.md`](setup/README.md) — contributor tooling and agent setup
