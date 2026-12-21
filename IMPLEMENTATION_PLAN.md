# Implementation Plan — Trackiva

## 1. Goal
Build **Trackiva**, an offline-first Flutter mobile application (Android + Web preview) with Material 3 light and dark themes.

- **Statement**: People may not know where to begin when they need to learn about an awareness tracker. The app provides a structured awareness resource with important definitions, rights, responsibilities, and guidance.
- **Outcome**: Users can maintain organized awareness tracker records, update entries over time, and retrieve a clear summary of current status.

---

## 2. App Identity & Target Platforms
- **App Name**: Trackiva
- **Project Name**: `trackiva`
- **Package / Org ID**: `com.example.trackiva`
- **Working Folder**: `Source-Code/`
- **Platforms**: `android`, `web` (Chrome web preview for development and screenshots)
- **Authentication**: None required (fully local, offline-first)

---

## 3. Screens & Navigation

### Bottom Navigation (`NavigationBar` — 4 items)
1. **Overview** (`Icons.dashboard_outlined` / `Icons.dashboard`) — Summary KPI cards, overall progress ring, category breakdown, quick actions, and recent activity feed.
2. **Tracker** (`Icons.checklist_rtl_outlined` / `Icons.checklist_rtl`) — Searchable, filterable list of awareness tracker records with status badges, priority indicators, and a floating action button to add records.
3. **Learn** (`Icons.menu_book_outlined` / `Icons.menu_book`) — Structured awareness resource hub with four sections: **Definitions**, **Rights**, **Responsibilities** (interactive checklist), and **Guidance** (getting-started roadmap).
4. **Summary** (`Icons.analytics_outlined` / `Icons.analytics`) — Retrievable current-status report, category/status distributions, copyable plain-text summary export, theme mode selector, and demo data reset.

### Secondary Screens (pushed routes)
- **Record Form Screen** — Create or edit a tracker record (title, category, status, priority, target/review date, source/owner, description/notes).
- **Record Detail Screen** — Inspect a tracker record, switch status quickly, append timestamped update notes, review full chronological history, edit, or delete.
- **Guide Detail Screen** — Full reading view for a Definition, Right, Responsibility, or Guidance entry with bookmark toggle and a **Create Tracker Record** shortcut.

---

## 4. Data Model & Offline-First Persistence

### Persistence Approach
- **Storage**: `shared_preferences` storing versioned JSON payloads (`trackiva_records_v1`, `trackiva_checked_resp_v1`, `trackiva_bookmarks_v1`, `trackiva_theme_mode_v1`).
- **Why**: Works identically and reliably on both Android and Chrome Web with zero native database/FFI setup issues, enabling smooth offline use and consistent screenshots.
- **First-launch seeding**: Ships with curated, domain-structured awareness resources (definitions, rights, responsibilities, guidance) and a realistic starter set of tracker records when local storage is empty. Subsequent edits, deletions, checklist toggles, and bookmarks persist locally.

### Core Models (`lib/models/`)
- **`TrackerRecord`**:
  - `id` (`String`)
  - `title` (`String`)
  - `category` (`RecordCategory`: `definition`, `rights`, `responsibility`, `guidance`, `general`)
  - `status` (`RecordStatus`: `notStarted`, `inProgress`, `needsReview`, `completed`)
  - `priority` (`RecordPriority`: `low`, `medium`, `high`)
  - `summary` (`String`)
  - `ownerOrSource` (`String`)
  - `targetDate` (`DateTime?`)
  - `createdAt` (`DateTime`)
  - `updatedAt` (`DateTime`)
  - `updates` (`List<RecordUpdate>`)
- **`RecordUpdate`**:
  - `id` (`String`)
  - `timestamp` (`DateTime`)
  - `note` (`String`)
  - `previousStatus` (`RecordStatus?`)
  - `newStatus` (`RecordStatus?`)
- **`AwarenessResource`**:
  - `id` (`String`)
  - `type` (`ResourceType`: `definition`, `right`, `responsibility`, `guidance`)
  - `title` (`String`)
  - `shortDescription` (`String`)
  - `fullContent` (`String`)
  - `keyPoints` (`List<String>`)
  - `tags` (`List<String>`)
- **`StatusSummary`**:
  - Computed snapshot: total records, counts by status, counts by category, completion percentage, overdue/needs-review counts, responsibility checklist progress, bookmark count, and formatted plain-text export.

---

## 5. Theme & Visual Design
- **Design System**: Material 3 (`useMaterial3: true`), light + dark themes from `ColorScheme.fromSeed(seedColor: Color(0xFF0F766E))` (deep teal).
- **Semantic Status Colors**:
  - `Not Started`: neutral slate
  - `In Progress`: indigo/blue
  - `Needs Review`: warm amber
  - `Completed`: emerald green
- **Layout**: Rounded cards (`16px`), consistent spacing scale (`8/12/16/24`), clean typography hierarchy, responsive centered max-width wrapper (`ResponsiveBody`) so screens look polished on both phones and maximized Chrome desktop windows.

---

## 6. Folder-by-Folder Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   └── utils/
│       └── date_formatter.dart
├── models/
│   ├── awareness_resource.dart
│   ├── record_update.dart
│   ├── status_summary.dart
│   └── tracker_record.dart
├── data/
│   ├── local_storage_service.dart
│   ├── seed_records.dart
│   └── seed_resources.dart
├── state/
│   └── trackiva_controller.dart
├── widgets/
│   ├── empty_state_view.dart
│   ├── metric_card.dart
│   ├── progress_ring.dart
│   ├── responsive_body.dart
│   └── status_badge.dart
└── screens/
    ├── shell/
    │   └── app_shell.dart
    ├── overview/
    │   └── overview_screen.dart
    ├── tracker/
    │   ├── record_detail_screen.dart
    │   ├── record_form_screen.dart
    │   └── tracker_screen.dart
    ├── learn/
    │   ├── guide_detail_screen.dart
    │   └── learn_screen.dart
    └── summary/
        └── summary_screen.dart
```

---

## 7. Milestones, Screenshots & Verification

| Milestone | Scope / Deliverable | Screenshot | Verification |
|---|---|---|---|
| **M1** | Foundation, Material 3 light/dark theme, models, `LocalStorageService`, `TrackivaController`, seed data, and 4-tab `AppShell` navigation | `assets/screenshots/01-overview-shell.png` | `flutter analyze` (0 errors) + model/storage unit tests |
| **M2** | **Overview Dashboard** with live KPI cards, overall progress ring, category breakdown bars, quick actions, and recent updates feed | `assets/screenshots/02-overview-dashboard.png` | `flutter analyze` + overview widget test |
| **M3** | **Learn Resource Hub** (Definitions, Rights, Responsibilities checklist, Guidance), search, bookmarks, and `GuideDetailScreen` with "Create Tracker Record" shortcut | `assets/screenshots/03-learn-hub.png` | `flutter analyze` + learn hub & checklist widget tests |
| **M4** | **Awareness Tracker CRUD & Filtering** (`TrackerScreen` with search, status/category filters, sorting, and `RecordFormScreen` for create/edit/delete) | `assets/screenshots/04-tracker-list.png` | `flutter analyze` + tracker CRUD/filter tests |
| **M5** | **Record Detail & Update Timeline** (`RecordDetailScreen` with quick status changes, timestamped update notes, chronological history, edit/delete) | `assets/screenshots/05-record-detail.png` | `flutter analyze` + status update/timeline tests |
| **M6** | **Status Summary, Export & Polish** (`SummaryScreen` with retrievable status report, visual breakdowns, copy/preview plain-text export, theme toggle, demo reset, empty states, full test pass) | `assets/screenshots/06-summary-report.png` | `flutter analyze` + full `flutter test` suite |

### Post-Milestone Step
- **Step 5 — Release Artifacts & Final Report**: Final `flutter analyze` + `flutter test`, `flutter build apk --release` (`apk/trackiva-1.0.0.apk`), `flutter build appbundle --release` (`apk/trackiva-1.0.0.aab`), file sizes reported (binaries not committed), Windows keylogger status check, final commit checkpoint & report.

---

## 8. Dependencies (`Source-Code/pubspec.yaml`)
- `flutter` (SDK)
- `shared_preferences: ^2.3.5` (local offline-first JSON storage for Android + Web)
- `flutter_test` (SDK)
- `flutter_lints` (dev dependency from `flutter create`)

---

## 9. Risks & Open Questions
1. **Unrelated Git history on `origin/main`**: `https://github.com/SOCS-Elite-WR-2027/25BIT098.git` currently contains a single unrelated `Initial commit` (`f12055c`). Because force-pushing is prohibited, we will inspect and merge with `--allow-unrelated-histories` (or confirm your preferred branch strategy) before the first push in Step 3.
2. **Android SDK / Release build tooling**: No physical Android device/emulator is currently attached (`adb devices` is empty), so live screenshots are captured via Chrome Web (`flutter run -d chrome --web-port=8080`). Release APK/AAB build will be verified in Step 5.
3. **Keylogger status**: `setup/keylogger/Windows/logs/` currently contains only `.gitkeep`. Keylogger build/run checks will not be fabricated; Step 5 will report the real status of `check.ps1`.
4. **Export format**: Summary export uses an in-app formatted preview + copy-to-clipboard (works reliably across both Android and Web with zero extra permissions). Confirm if you also want file download/PDF export later.
