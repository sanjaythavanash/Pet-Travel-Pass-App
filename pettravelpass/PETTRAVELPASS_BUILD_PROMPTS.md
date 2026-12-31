# PetTravelPass --- Sequential Flutter Build Prompts

## Purpose

Use this document as the single source of truth for building
**PetTravelPass** in the existing Flutter project.

The project has already been initialized in:

`C:\Users\KPRCAS\Desktop\mobileapp2\pettravelpass`

`flutter pub get` has completed successfully. The project must continue
to support **Android APK and Web** from one Flutter codebase.

## Non-negotiable project rules

-   Use Flutter and Dart in the existing project. Do not create a second
    project or move the project.
-   Build the UI first. Add persistence and application logic only after
    the UI foundation and screens are reviewed.
-   Use a local, persistent, offline-first database. Do not use
    Firebase, Supabase, hosted databases, or any external database
    service.
-   Use SQLite locally. Use a Flutter-compatible approach that supports
    both Android and Web (for example, Drift with SQLite on native
    platforms and its supported Web/WASM setup). Verify current package
    compatibility before implementation.
-   Do not add a custom server, Node.js backend, or cloud API as a
    requirement for core app functionality.
-   Keep Android and Web behavior consistent where the platform allows
    it. Handle platform-specific storage and file access explicitly.
-   Preserve the existing `project_rules.md`, project files, and user
    work. Never overwrite or delete files without first inspecting them
    and explaining why.
-   Prefer small, maintainable features, clear folder boundaries,
    reusable widgets, and typed models.
-   Do not add packages unless they are needed. Explain the reason for
    each new dependency.
-   Do not claim a feature works until it has been run and tested on the
    relevant target.
-   Do not silently skip a prompt, invent completion, or continue past a
    failing test/build.

## How to run this document

Paste the **Master Execution Prompt** below into the coding agent in VS
Code with this Markdown file and the project folder available.

The agent must execute prompts **in numerical order, one prompt at a
time**. After each prompt it must: 1. Inspect the changes it made. 2.
Run the checks/tests relevant to that prompt. 3. Fix failures caused by
its changes before moving on. 4. Summarize files changed, behavior
added, and test results. 5. Show the exact Git commands for a commit and
wait for the user to confirm the commit succeeded before starting the
next prompt.

Do not batch several prompts into one large implementation. A prompt is
complete only when its acceptance criteria pass and its Git commit has
been made.

### Master Execution Prompt

> Read `PETTRAVELPASS_BUILD_PROMPTS.md` completely before changing any
> code. Treat its project rules and numbered prompts as the
> implementation specification.
>
> Work only in the existing PetTravelPass Flutter project. First inspect
> the repository, `project_rules.md`, current Git state, Flutter
> configuration, and existing files. Do not overwrite or delete existing
> work. Confirm the project root contains `pubspec.yaml`.
>
> Execute Prompt 01 through Prompt 25 strictly in order, one prompt per
> work cycle. Do not skip, merge, or anticipate later prompts. Before
> each prompt, state its goal and acceptance criteria. Implement only
> that prompt's scope.
>
> After each prompt, format and analyze the Dart code, run the relevant
> tests, and run a suitable build or launch check when applicable. Fix
> errors introduced by the current prompt. Then report: (a) files
> changed, (b) implementation summary, (c) commands run and results, (d)
> known limitations, and (e) the proposed commit message.
>
> **Git is mandatory after every prompt.** Check `git status`, review
> `git diff`, and show the exact commands to stage only the files
> belonging to that prompt and create a commit. Do not stage secrets,
> generated build output, local databases, signing keys, or unrelated
> user changes. Do not amend or rewrite earlier commits. Wait for me to
> confirm that the commit succeeded before starting the next prompt. If
> Git identity is missing, explain the exact `git config` commands
> needed and wait; do not invent my identity. Push only if I explicitly
> ask and a remote is configured.
>
> If a prompt fails, stop at that prompt, explain the failure, and work
> only on fixing that prompt. Never continue while the project is in a
> broken state. If a requirement is ambiguous, ask one focused question
> rather than inventing a product decision.
>
> Start with Prompt 01 only. Do not execute all 25 prompts in one
> uninterrupted run.

------------------------------------------------------------------------

# Phase 1 --- Project foundation and UI direction

## Prompt 01 --- Inspect and baseline the existing project

> Inspect the existing PetTravelPass Flutter project and its
> `project_rules.md`. Confirm the current project root, Flutter/Dart
> versions, enabled platforms, dependencies, folder structure, Git
> repository status, and whether Android and Web targets are configured.
> Do not modify application code or remove files. Run the existing
> baseline checks that are safe to run, and report any pre-existing
> warnings or failures. Preserve all existing work.
>
> **Acceptance criteria:** project root and current structure are
> identified; existing files and Git changes are recorded; baseline
> problems are distinguished from future implementation problems.

**After Prompt 01 --- Git checkpoint**

``` cmd
git status
git diff --check
git diff
```

If this is not already a Git repository, initialize it only after
confirming the folder is the PetTravelPass project:

``` cmd
git init
```

Then stage only the intended project files and commit:

``` cmd
git add .
git status
git commit -m "chore: inspect and baseline PetTravelPass project"
```

Review the staged files before committing. Do not commit secrets,
generated build output, local databases, or signing files.

## Prompt 02 --- Establish a clean Flutter project structure

> Based on the inspected project, establish a maintainable Flutter
> folder structure for PetTravelPass. Separate app startup, shared
> design components, feature screens, models, services/repositories, and
> utilities. Keep the structure simple and avoid creating empty folders
> or speculative abstractions. Preserve the existing platform folders
> and project configuration. Do not implement database logic or real
> feature behavior yet.
>
> **Acceptance criteria:** the structure is understandable, the app
> still compiles, and existing project instructions and platform support
> remain intact.

**After Prompt 02 --- Git checkpoint**

``` cmd
git status
git diff --check
git diff
flutter analyze
git add <reviewed-files-for-prompt-02>
git commit -m "chore: organize Flutter project structure"
```

## Prompt 03 --- Define app theme and design system

> Create the PetTravelPass visual foundation: app color palette,
> typography, spacing scale, corner radii, elevation, icon conventions,
> and reusable theme configuration. Aim for a polished, trustworthy
> pet-travel product. Support responsive layouts for narrow mobile
> screens and wider web screens. Avoid implementing feature-specific
> screens or database behavior in this prompt.
>
> **Acceptance criteria:** the theme is centralized, reusable, readable,
> responsive, and applied to the app without breaking startup.

**After Prompt 03 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-03>
git commit -m "feat: add PetTravelPass design system"
```

# Phase 2 --- UI implementation (no database yet)

## Prompt 04 --- App shell and navigation

> Build the main PetTravelPass app shell and navigation structure for
> Android and Web. Provide an appropriate mobile navigation pattern and
> a responsive web navigation pattern. Add placeholder destinations for
> the planned main sections, with clear selected states and accessible
> labels. Keep navigation functional, but do not add persistence or real
> feature logic.
>
> **Acceptance criteria:** navigation works between placeholder
> sections; layouts adapt to mobile and desktop widths; no overflow on
> common screen sizes.

**After Prompt 04 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-04>
git commit -m "feat: add responsive app shell and navigation"
```

## Prompt 05 --- Home dashboard UI

> Build the PetTravelPass home dashboard UI using realistic but clearly
> temporary sample data. Include a welcoming header, pet summary area,
> upcoming-travel or travel-readiness summary, quick actions, and useful
> empty states. Keep the design calm and clear rather than crowded. Do
> not connect a database.
>
> **Acceptance criteria:** dashboard renders with sample data, handles
> small and large layouts, and its buttons navigate to the appropriate
> placeholder destinations.

**After Prompt 05 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-05>
git commit -m "feat: build PetTravelPass home dashboard UI"
```

## Prompt 06 --- Pet list and pet profile UI

> Build the pet list and pet profile screens using temporary sample
> data. Show useful pet information such as name, photo/avatar, species,
> breed, age or date of birth, and a concise profile summary. Add clear
> empty, loading-placeholder, and populated visual states. Do not
> implement persistence or editing logic yet.
>
> **Acceptance criteria:** users can navigate from the pet list to a pet
> profile; layouts are responsive; missing optional information is
> displayed gracefully.

**After Prompt 06 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-06>
git commit -m "feat: build pet list and profile screens"
```

## Prompt 07 --- Add and edit pet form UI

> Create polished Add Pet and Edit Pet forms. Include appropriate fields
> for pet identity and basic details, validation presentation,
> required-field indicators, save/cancel actions, and a way to select or
> display a pet image where supported. At this stage, use temporary
> in-memory form state only; do not add database persistence.
>
> **Acceptance criteria:** fields accept input, validation feedback is
> understandable, and the form can be opened and dismissed without
> crashes.

**After Prompt 07 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-07>
git commit -m "feat: add pet form UI"
```

## Prompt 08 --- Health and document screens UI

> Build the UI for a pet health-records area and a travel-documents
> area. Present record/document cards with useful metadata such as
> title, category, date, expiry date where relevant, and status. Include
> empty states and clear add/view actions. Use sample data only; do not
> implement file persistence or database storage.
>
> **Acceptance criteria:** users can navigate to both areas; cards and
> empty states render responsively; long titles and missing dates do not
> break the layout.

**After Prompt 08 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-08>
git commit -m "feat: build health and document screens UI"
```

## Prompt 09 --- Travel planning UI

> Build the travel-planning screens and UI for creating and viewing a
> trip. Include destination, travel dates, travel mode, selected pet,
> and a trip summary. Add a travel-readiness/checklist presentation
> using sample data. Do not add external maps, booking services, network
> APIs, or database logic.
>
> **Acceptance criteria:** trip screens are navigable, form layout is
> responsive, and sample trip information is displayed clearly.

**After Prompt 09 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-09>
git commit -m "feat: build travel planning UI"
```

## Prompt 10 --- Settings, help, and UI consistency

> Build the Settings and Help/About screens. Include only settings that
> can be supported locally by this app, such as appearance preferences
> if already implemented, app information, privacy explanation, and help
> content. Review the UI across all existing screens for consistent
> spacing, typography, buttons, cards, empty states, and responsive
> behavior. Do not add account login or cloud settings.
>
> **Acceptance criteria:** all planned UI destinations have a coherent
> screen; navigation and responsive layouts are consistent; no feature
> claims imply cloud functionality.

**After Prompt 10 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
git add <reviewed-files-for-prompt-10>
git commit -m "feat: complete initial PetTravelPass UI screens"
```

# Phase 3 --- Models and local data layer

## Prompt 11 --- Define domain models

> Define typed Dart models for the app's core local data: pets, health
> records, travel documents, trips, and checklist items. Use stable IDs,
> appropriate date types, nullability, and validation-friendly fields.
> Add serialization only where needed for the selected local storage
> approach. Do not connect UI screens to persistence yet.
>
> **Acceptance criteria:** models are clear and testable; serialization
> round-trip tests pass where serialization is implemented; no sensitive
> data is hard-coded.

**After Prompt 11 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-11>
git commit -m "feat: define PetTravelPass domain models"
```

## Prompt 12 --- Select and configure cross-platform local storage

> Implement the local persistence foundation using SQLite with a
> Flutter-compatible solution that supports Android and Web. Evaluate
> the current stable compatibility and setup requirements before
> choosing the package. If using Drift, configure native SQLite and the
> supported Web/WASM setup correctly, including required assets and
> initialization. Keep all data local to the user's device/browser
> profile. Do not add Firebase, Supabase, a hosted database, or a
> server.
>
> **Acceptance criteria:** storage initializes on Android and Web using
> the documented platform-specific setup; a minimal create/read test
> passes on each available target; storage failures are surfaced
> clearly.

**After Prompt 12 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-12>
git commit -m "feat: configure cross-platform local database"
```

## Prompt 13 --- Repository and data access layer

> Create repositories or equivalent data-access classes for pets, health
> records, travel documents, trips, and checklist items. Keep
> SQL/database details out of widgets. Provide typed create, read,
> update, and delete operations where appropriate, and handle missing
> records and storage errors.
>
> **Acceptance criteria:** repository tests cover core CRUD behavior; UI
> widgets do not directly issue SQL; data access remains local and
> offline-first.

**After Prompt 13 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-13>
git commit -m "feat: add local data repositories"
```

## Prompt 14 --- Local database migrations and data integrity

> Add schema versioning and safe migrations for the local database.
> Define required constraints and sensible indexes. Ensure deleting or
> editing related records behaves predictably and does not leave invalid
> references. Do not discard user data during upgrades. Add tests for
> schema creation and migration paths.
>
> **Acceptance criteria:** fresh database creation and migration tests
> pass; data relationships are consistent; destructive migration
> behavior is not used.

**After Prompt 14 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-14>
git commit -m "feat: add database migrations and integrity checks"
```

## Prompt 15 --- App state management

> Introduce a consistent state-management approach for the app and
> connect it to the repositories. Use the selected approach consistently
> rather than mixing patterns. Add loading, success, empty, and error
> states. Keep business rules outside presentation widgets and avoid
> unnecessary global state.
>
> **Acceptance criteria:** feature state is testable;
> loading/error/empty states are handled; app startup and navigation
> remain stable on Android and Web.

**After Prompt 15 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-15>
git commit -m "feat: connect app state to local repositories"
```

# Phase 4 --- Feature functionality

## Prompt 16 --- Pet management functionality

> Connect the pet list, profile, Add Pet, and Edit Pet screens to the
> local repositories. Implement create, view, update, and delete flows
> with validation and confirmation for destructive actions. Ensure
> changes remain after app restart or browser reload. Handle image
> selection/storage according to platform capabilities and document any
> platform limitation.
>
> **Acceptance criteria:** pet CRUD works with local persistence on
> Android and Web; validation and confirmation work; tests cover the
> main flows.

**After Prompt 16 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-16>
git commit -m "feat: implement local pet management"
```

## Prompt 17 --- Health records and travel documents functionality

> Connect health records and travel documents screens to local storage.
> Implement add, view, edit, and delete flows with relevant dates,
> categories, notes, and expiry/status information. For attachments, use
> platform-appropriate local file handling and clearly handle browser
> limitations. Do not upload files anywhere.
>
> **Acceptance criteria:** records and document metadata persist
> locally; attachment behavior is explicit per platform; invalid dates
> and missing files are handled gracefully.

**After Prompt 17 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-17>
git commit -m "feat: implement local health and document records"
```

## Prompt 18 --- Trips and travel checklist functionality

> Connect trip planning to local storage. Implement create, view, edit,
> and delete trip flows and allow checklist items to be marked complete.
> Associate a trip with a selected pet where appropriate. Show useful
> travel-readiness summaries based only on locally stored information.
> Do not integrate booking, live maps, or external travel APIs.
>
> **Acceptance criteria:** trips and checklist progress persist locally;
> pet associations remain valid; readiness summaries update when
> relevant local records change.

**After Prompt 18 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-18>
git commit -m "feat: implement local trips and checklists"
```

## Prompt 19 --- Search, filtering, and sorting

> Add useful local search, filtering, and sorting to pet, health-record,
> document, and trip lists. Keep operations local and efficient. Provide
> clear no-results states and a way to clear filters. Do not add a
> remote search service.
>
> **Acceptance criteria:** search and filters return correct local
> results; clearing filters restores the full list; tests cover
> representative combinations.

**After Prompt 19 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-19>
git commit -m "feat: add local search and filtering"
```

## Prompt 20 --- Local preferences and data management

> Implement supported local preferences and a data-management screen.
> Include clear information about where app data is stored and what
> clearing app data means. If export/import is included, use a
> documented local file format, validate imported data, and protect
> against accidental overwrite. Never send data to a server.
>
> **Acceptance criteria:** preferences persist locally; any
> export/import flow is validated and tested; destructive data actions
> require confirmation.

**After Prompt 20 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-20>
git commit -m "feat: add local preferences and data management"
```

## Prompt 21 --- Validation, errors, and accessibility

> Review all feature flows for input validation, useful error messages,
> empty/loading states, keyboard behavior, focus order, semantic labels,
> contrast, and touch-target sizes. Fix issues without changing the
> established product scope. Make sure the app remains usable with
> keyboard navigation on Web.
>
> **Acceptance criteria:** validation and error handling are consistent;
> accessibility basics are addressed; tests cover important validation
> and failure cases.

**After Prompt 21 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-21>
git commit -m "fix: improve validation and accessibility"
```

# Phase 5 --- Verification and release readiness

## Prompt 22 --- Automated test coverage

> Add or improve unit and widget tests for models, repositories, state
> management, navigation, forms, and the most important user journeys.
> Use isolated test storage and deterministic test data. Do not rely on
> a real personal database or real user files in tests.
>
> **Acceptance criteria:** tests pass; critical CRUD and navigation
> flows have coverage; test setup does not modify real user data.

**After Prompt 22 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-22>
git commit -m "test: cover PetTravelPass core workflows"
```

## Prompt 23 --- Android and Web compatibility review

> Run a platform compatibility review for Android and Web. Check
> responsive layouts, browser refresh behavior, local persistence, file
> handling, navigation, keyboard interaction, and platform-specific
> initialization. Fix issues that prevent supported core workflows.
> Clearly list any unavoidable differences between platforms.
>
> **Acceptance criteria:** core workflows work on both targets;
> platform-specific limitations are documented; no platform is falsely
> marked as verified if it was not run.

**After Prompt 23 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
flutter build web
git add <reviewed-files-for-prompt-23>
git commit -m "test: verify Android and Web compatibility"
```

## Prompt 24 --- Performance and final UI polish

> Review app startup, screen rendering, list performance, unnecessary
> rebuilds, asset sizes, and responsive behavior. Remove only clearly
> unused code or dependencies introduced by this project, and do not
> remove user files. Polish spacing and visual consistency without
> redesigning completed screens. Verify that local data remains intact.
>
> **Acceptance criteria:** no obvious performance regressions; analyzer
> and tests pass; UI remains consistent across mobile and desktop
> widths.

**After Prompt 24 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
git add <reviewed-files-for-prompt-24>
git commit -m "perf: polish PetTravelPass performance and UI"
```

## Prompt 25 --- Release builds and handover

> Prepare PetTravelPass for local release testing. Verify app metadata,
> application ID, version, icons, and platform configuration without
> inventing signing credentials. Build the Web release and Android APK.
> Do not publish to an app store or deploy the Web app. Report exact
> build commands, output locations, test results, platform limitations,
> and any remaining release tasks. Ensure secrets and signing
> credentials are not committed.
>
> **Acceptance criteria:** `flutter build web` succeeds;
> `flutter build apk` succeeds when the local Android toolchain supports
> it; build outputs are identified; final Git status is clean after the
> commit.

**After Prompt 25 --- Git checkpoint**

``` cmd
git status
git diff --check
flutter analyze
flutter test
flutter build web
flutter build apk
git add <reviewed-files-for-prompt-25>
git commit -m "chore: prepare PetTravelPass release builds"
git status
```

------------------------------------------------------------------------

## Git rules for every checkpoint

-   Use one commit per completed prompt.
-   Review `git diff` before staging.
-   Prefer staging explicit files (`git add path\to\file`) instead of
    `git add .` once the project contains generated or unrelated files.
-   Never commit `.env` files, passwords, API keys, signing keys,
    keystores, local user databases, or private documents.
-   Do not commit `build/`, `.dart_tool/`, or other generated outputs
    unless a specific project requirement explicitly says otherwise.
-   Do not push automatically. A local commit is the required
    checkpoint; pushing is a separate user-approved action.
-   If a commit fails, stop and resolve the Git issue before beginning
    the next prompt.

## Completion checklist

-   [ ] All 25 prompts completed in order.
-   [ ] A reviewed Git commit exists for every prompt.
-   [ ] `flutter analyze` passes.
-   [ ] `flutter test` passes.
-   [ ] Android APK build succeeds.
-   [ ] Web release build succeeds.
-   [ ] Local persistence verified on Android and Web.
-   [ ] No external database or cloud backend was introduced.
-   [ ] No secrets, signing credentials, or private user data were
    committed.
-   [ ] Remaining limitations and release steps are documented.
