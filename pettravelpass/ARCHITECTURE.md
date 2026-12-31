# PetTravelPass Architecture

This document defines the folder conventions for the PetTravelPass Flutter app.
Directories are created only when code is added to them (no empty placeholder folders).

## Top-Level Layout

- `lib/main.dart` — App entry point (`runApp`).
- `lib/app.dart` — Root `PetTravelPassApp` widget and top-level `MaterialApp` configuration.
- `lib/core/` — Cross-cutting app configuration, constants, theme (Prompt 03), and pure utilities.
- `lib/shared/` — Reusable UI components shared across multiple features (e.g. `lib/shared/widgets/`).
- `lib/data/` — Local persistence layer introduced in Phase 3:
  - `lib/data/models/` — Typed domain models.
  - `lib/data/database/` — Cross-platform SQLite setup and migrations (Android & Web).
  - `lib/data/repositories/` — Data-access classes keeping storage logic out of widgets.
- `lib/services/` — Platform-specific or non-UI services (e.g. local file handling, backup/export).
- `lib/features/` — Feature-first modules:
  - `lib/features/<feature>/presentation/` — Screens and feature-specific widgets.
  - `lib/features/<feature>/state/` — Feature state controllers once state management is added.

## UI Import Convention

All Dart UI files import `package:material_ui/material_ui.dart` (declared in `pubspec.yaml`).
Keep imports consistent across the codebase rather than mixing with `package:flutter/material.dart`.
