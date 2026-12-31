# Changelog

## 1.0.0+1

- Established clean feature-first Flutter architecture (`lib/core`, `lib/data`, `lib/services`, `lib/shared`, `lib/features`).
- Implemented Material 3 light and dark themes with responsive breakpoints for Android and Web.
- Built responsive navigation shell (`NavigationBar` on mobile, `NavigationRail` on tablet/web).
- Implemented offline-first SQLite persistence (`sqflite` on Android, `sqflite_common_ffi_web` + `sqlite3.wasm` on Web) with foreign-key cascades and indexes.
- Added full local CRUD for Pets, Health Records, Travel Documents, Trips, and Checklists.
- Added local search, filtering, sorting, theme persistence, and validated JSON backup export/import.
- Verified with `dart analyze`, 18 unit/widget tests, Web release build, and Android APK release build.
