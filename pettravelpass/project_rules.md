# Pet Travel Pass

## Project
Build a modern, responsive Pet Travel Pass application using Flutter and Dart.

**Platforms:** Android APK and Web  
**UI:** Material 3, Light/Dark themes  
**Storage:** Local persistent database  
**Architecture:** Clean, modular and reusable

## Core Features
- Pet profiles and owner details
- Health and vaccination records
- Document management
- Travel planning
- Travel preparation checklists
- Digital Pet Travel Pass
- Reminders and PDF export
- Local backup and restore

## Development Rules
1. Follow the existing repository structure and workflow.
2. Support Android and Web from one Flutter codebase.
3. Keep core features working offline.
4. Do not use Firebase, Supabase or external databases.
5. Use reusable widgets and maintainable code.
6. Handle Android and Web file storage separately where necessary.
7. Never implement keylogging or keyboard monitoring.
8. Do not break previously completed features.
9. Run `flutter analyze` and relevant tests after changes.
10. Report completed work, modified files and test results.
11. Follow prompts sequentially; never skip milestones.
12. Wait for approval before moving to the next prompt.
13. Ask before every Git commit or push.
14. Never claim untested functionality works.

## Development Workflow
- Follow the 25 prompts in order.
- Complete UI before database integration.
- Test each feature before proceeding.
- Maintain README.md and CHANGELOG.md.
- Capture genuine screenshots of completed UI.
- Preserve existing useful template workflows.

## Final Deliverables
- Working Flutter Android application.
- Release APK and AAB.
- Working Flutter Web build.
- Persistent offline-first data.
- Complete project documentation.

## Build Commands

```bash
flutter build apk --release
flutter build appbundle --release
flutter build web --release
```

The Web build must be hosted separately for public access.

The Digital Pet Travel Pass is an informational pass, not an official government certificate.