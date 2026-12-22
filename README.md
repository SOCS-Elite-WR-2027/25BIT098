# Trackiva — Legal Awareness & Status Tracker

- **App Name:** Trackiva
- **App / Student ID:** 2526J0904 (SUDHAKARAN C, II B IT)
- **Domain:** Legal Awareness
- **Platform:** Flutter (Android & Web) — Offline-first

## Problem & Solution
People often do not know where to begin when learning about legal awareness, rights, and responsibilities. Trackiva combines a structured awareness resource with a personal status tracker so users can learn essential concepts and track obligations over time on their own device.

## Key Features
1. **Overview Dashboard:** Live KPI cards (Total Records, Completed, In Progress, Needs Review), overall progress ring, category breakdown, and overdue alerts.
2. **Awareness Tracker:** Create, view, search, and filter awareness records by status (`Not Started`, `In Progress`, `Needs Review`, `Completed`), category (`Definitions`, `Rights`, `Responsibilities`, `Guidance`, `General`), and priority (`Low`, `Medium`, `High`).
3. **Learn Hub:** Structured guides covering Definitions, Rights, Responsibilities, and Guidance, complete with search, bookmarks, and a responsibility checklist.
4. **Record Detail & Status Timeline:** Quick status updates with a chronological history of notes and changes for every record.
5. **Status Summary & Report Export:** Visual breakdown by status, category, and priority, plus a plain-text report export option.
6. **Theme & Demo Reset:** Supports theme switching and resetting demo data offline.

## Target End Users
- Students and everyday individuals who want to understand their basic legal rights and responsibilities.
- Anyone needing a simple, offline tool to organize personal awareness records, deadlines, and review statuses.

## Technical Flow
1. **Entry & Navigation:** Material Design 3 Flutter app (`main.dart` / `app.dart`) with a 4-tab `NavigationBar` (**Overview**, **Tracker**, **Learn**, **Summary**).
2. **Local Data & State:** Fully offline, on-device storage and state management tracking records, status timelines, bookmarks, and checklist progress.
3. **Verification & Packaging:**
   - Static analysis: `flutter analyze` (0 errors, 0 warnings)
   - Automated testing: `flutter test` (34 unit & widget tests passing)
   - Release build: `flutter build apk --release` (`app-release.apk`, 49.5 MB)