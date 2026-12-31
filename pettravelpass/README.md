# PetTravelPass

An offline-first **Pet Travel Pass** application built with **Flutter** and **Dart** for **Android** and **Web** from a single codebase.

> **Disclaimer:** The Digital Pet Travel Pass is an informational pass, not an official government certificate.

---

## Features

- **Home Dashboard:** Overview of your pets, upcoming trip readiness, health/document expiry alerts, and quick actions.
- **Pet Profiles & Digital Travel Pass:** Manage pet identity (name, species, breed, date of birth, weight, microchip ID, photo reference), owner & emergency contact details, and travel notes.
- **Health Records & Travel Documents:** Track vaccinations, vet checkups, medications, certificates, and permits with automatic status badges (`Valid`, `Due soon`, `Expired`, `No expiry`).
- **Trips & Preparation Checklists:** Plan trips with destination, travel mode, dates, assigned pet, and interactive preparation checklists with readiness progress.
- **Search, Filtering & Sorting:** Instant local search and filtering across pets, health records, documents, and trips.
- **100% Offline-First Storage:**
  - **Android:** Local SQLite (`sqflite`)
  - **Web:** Local SQLite WASM + IndexedDB (`sqflite_common_ffi_web`, `web/sqlite3.wasm`, `web/sqflite_sw.js`)
  - **Preferences:** Local `shared_preferences` (Light / Dark / System theme)
- **Local JSON Backup & Restore:** Export all records to a validated JSON backup or import/merge from a backup—never sent to any external server.

---

## Project Structure

```text
pettravelpass/
├── android/                  # Android platform configuration
├── web/                      # Web platform configuration + SQLite WASM assets
├── lib/
│   ├── main.dart             # App entry point
│   ├── app.dart              # Root PetTravelPassApp widget & bootstrap
│   ├── core/
│   │   ├── constants/        # App-wide constants & disclaimers
│   │   ├── state/            # AppController & AppScope (ChangeNotifier)
│   │   └── theme/            # Material 3 light/dark themes, colors, spacing
│   ├── data/
│   │   ├── database/         # Cross-platform AppDatabase & migrations
│   │   ├── models/           # Pet, HealthRecord, TravelDocument, Trip, ChecklistItem
│   │   └── repositories/     # Typed CRUD repositories & PreferencesRepository
│   ├── features/
│   │   ├── home/             # Home dashboard
│   │   ├── pets/             # Pet list, profile/pass, add/edit form
│   │   ├── health/           # Health records & travel documents
│   │   ├── trips/            # Trip planning & preparation checklists
│   │   └── settings/         # Appearance, JSON backup/restore, privacy & help
│   ├── services/             # BackupService (JSON export/import validation)
│   └── shared/widgets/       # AppShell, AppPageContainer, EmptyStateView, StatusBadge
├── test/                     # Unit and widget tests
├── ARCHITECTURE.md           # Architecture & import conventions
├── CHANGELOG.md              # Release changelog
└── pubspec.yaml              # Dependencies & SDK constraints
```

---

## Getting Started

### Prerequisites
- Flutter 3.47+ (tested on Flutter 3.50.4 / Dart 3.14.4)
- Java OpenJDK 17 & Android SDK (for Android builds)

### Run Locally
```bash
cd pettravelpass
flutter pub get

# Run on Web (Chrome)
flutter run -d chrome

# Run on Android device/emulator
flutter run
```

### Run Tests & Analyzer
```bash
dart analyze
flutter test
```

### Release Builds
```bash
# Web release (outputs to build/web/)
flutter build web --release

# Android APK release (outputs to build/app/outputs/flutter-apk/app-release.apk)
flutter build apk --release
```
