# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [23d9865] - 2026-12-29 12:20:00 IST

- **Progression**: `af00622` --> `23d9865`
- **Old Commit Hash**: `af00622`
- **New Commit Hash**: `23d9865`
- **Timestamp (IST)**: `2026-12-29 12:20:00 IST`
- **Commit Message**: `Add login page and search functionality`

### Progression Summary
Added `LoginScreen` (`lib/screens/auth/login_screen.dart`) with email/password validation, show/hide password toggle, and `HomeScreen` navigation integration without hardcoded credentials.
Added a real-time search box (`Search supplies, resources and activities...`) on `HomeScreen` with clear button, live filtering across supplies, checklist activities, and resources, and a friendly empty-state view.
Verified `flutter pub get`, `flutter analyze` (0 issues), `flutter test` (38/38 passed), and `flutter build apk --release` (`build/app/outputs/flutter-apk/app-release.apk`, 47.83 MB).

---

## [ac82c94] - 2026-12-28 19:00:00 IST

- **Progression**: `942cecf` --> `93b21da` --> `ac82c94`
- **Old Commit Hash**: `942cecf`
- **New Commit Hash**: `ac82c94`
- **Timestamp (IST)**: `2026-12-28 19:00:00 IST`
- **Commit Message**: `phase 24 - screen integration tests and dialog lifecycle fixes`

### Progression Summary
Completed Phases 07–24 covering offline JSON storage (`LocalStorage`), persistent repositories, assessment history & category breakdown, priority recommendations engine & UI, supply categories/search/steppers/low-stock alerts, responsible share log & summary export, checklist priority/search/templates, privacy & security controls, accessibility semantics & touch targets, error recovery banner, debounced search & rendering optimizations, and 35 passing unit/widget/integration tests.

### Keylogger Report
Phases 17–24 were resumed and verified on branch `supplyshare` (`origin` at `SupplyShare.git`) with `flutter analyze` (0 issues) and `flutter test` (35/35 passed).

---

## [942cecf] - 2026-12-28 15:05:11 IST

- **Progression**: `a1290ca` --> `7966228` --> `942cecf`
- **Old Commit Hash**: `a1290ca`
- **New Commit Hash**: `942cecf`
- **Timestamp (IST)**: `2026-12-28 15:05:11 IST`
- **Commit Message**: `phase 06 - home dashboard`

### Progression Summary
Added `ChecklistItem`, `ChecklistRepository`, and `ChecklistService` with starter essentials, toggleable completion, and ratio tracking.
Implemented `AssessmentScreen` (5-question preparedness assessment), `ChecklistScreen`, `SuppliesScreen`, and `TipsScreen`.
Upgraded `HomeScreen` into a responsive dashboard with a welcome banner, live readiness overview, interactive saved checklist, and functional navigation cards.
Verified zero analyzer issues (`flutter analyze`) and passing unit/widget tests (`flutter test`, 11/11 passed across 320x640, 390x844, and 840x1200).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__14-00-01.log` records the session activity around the Phase 6 dashboard work.
It reflects the prompt 6 instructions and follow-up repo alignment for `SupplyShare.git` on branch `supplyshare`.
Only `Source-Code/` files were committed; keylogger binaries and `.log` files remain untracked.

---

## [a1290ca] - 2026-12-28 13:54:31 IST

- **Progression**: `483d056` --> `26c94f9` --> `a1290ca`
- **Old Commit Hash**: `483d056`
- **New Commit Hash**: `a1290ca`
- **Timestamp (IST)**: `2026-12-28 13:54:31 IST`
- **Commit Message**: `phase 05 - splash screen`

### Progression Summary
Added `OnboardingIllustration` with three custom vector-styled scenes (preparedness kit, responsible sharing hub, and assessment mini-dashboard) in navy blue, light blue, and white with dark-mode support.
Upgraded `OnboardingScreen` into three illustrated slides explaining SupplyShare & Preparedness, Responsible Supply Sharing, and Smart Assessment Features with category pills and checkmark highlights.
Added responsive `Skip`, `Back`, `Next`, and `Get Started` controls with animated pill page indicators and compact-screen scaling.
Updated `AppStrings` and `widget_test.dart` to test stepping through all three slides to `HomeScreen`; verified `flutter analyze` (0 issues) and `flutter test` (8/8 passed).

### Keylogger Report
The newest log `setup/keylogger/Windows/logs/2026-12-28__13-00-05.log` grew from 195 bytes to 912 bytes and records the prompt 5 request typed in VS Code.
It captures asking for three onboarding screens covering supplyshare, preparedness, responsible supply sharing, and assessment features with illustrations, Next, Skip, and Get Started buttons.
It also records the requested commit message (`phase 05 - splash screen`) and push target (`origin supplyshare`).
Only the 4 `Source-Code/` files were committed; keylogger binaries and `.log` files remain untracked.

---

## [483d056] - 2026-12-28 13:42:43 IST

- **Progression**: `5e70e72` --> `21b2766` --> `483d056`
- **Old Commit Hash**: `5e70e72`
- **New Commit Hash**: `483d056`
- **Timestamp (IST)**: `2026-12-28 13:42:43 IST`
- **Commit Message**: `phase 04 - splash screen`

### Progression Summary
Added the reusable `SupplyShareLogo` badge widget combining supply-box and exchange iconography in the navy blue, light blue, and white palette.
Implemented `SplashScreen` with smooth scale/fade/slide entrance animations, app name, tagline, animated loading progress bar, and automatic fade transition to `OnboardingScreen`.
Added `OnboardingScreen` with 3 responsive slides, animated page indicator dots, `Skip`/`Next`/`Get Started` controls, and fixed a 16px header overflow at 320px width.
Updated `SupplyShareApp` to launch on `SplashScreen` and verified `flutter analyze` (0 issues) and `flutter test` (7/7 passed across 320x640, 390x844, and 840x1200).

### Keylogger Report
The newest log `setup/keylogger/Windows/logs/2026-12-28__13-00-05.log` (195 bytes) records checking the `supplyshare` branch on GitHub in Chrome and typing the prompt 4 request in VS Code.
It captures the instructions to build the splash screen with logo, app name, tagline, and onboarding navigation, then commit as `phase 04 - splash screen` and push to `origin supplyshare`.
Earlier log `2026-12-28__12-01-29.log` (2161 bytes) precedes this phase.
Only the 7 `Source-Code/` files were committed; keylogger binaries and `.log` files remain untracked.

---

## [5e70e72] - 2026-12-28 12:48:57 IST

- **Progression**: `050b375` --> `5e70e72`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `5e70e72`
- **Timestamp (IST)**: `2026-12-28 12:48:57 IST`
- **Commit Message**: `phase 03 - supplyshare ui theme`

### Progression Summary
Scaffolded the `supplyshare` Flutter Android project in `Source-Code/` with minimal dependencies (`flutter` and `material_ui`), verified APK build compatibility (`app-release.apk`, 40.96 MB).
Organized `Source-Code/lib/` into a scalable folder structure (`constants/`, `data/`, `models/`, `screens/`, `services/`, `theme/`, `widgets/`).
Added a Material 3 light and dark UI theme using navy blue, light blue, and white with readable typography, rounded cards, and responsive home screen layouts.
Verified zero analyzer issues (`flutter analyze`) and passing unit/widget tests across compact phone, standard phone, and tablet viewports (`flutter test`, 6/6 passed).

### Keylogger Report
The newest file in `setup/keylogger/Windows/logs/` is `2026-12-28__12-01-29.log`, which is currently 0 bytes.
The most recent non-empty log, `2026-12-28__11-03-30.log` (995 bytes), captures the VS Code prompts requesting `supplyshare` scaffolding, the scalable folder structure, and pushing to GitHub.
Earlier session log `2026-12-28__10-49-48.log` (506 bytes) precedes these code changes.
All committed files are restricted to `Source-Code/`; keylogger binaries and `.log` files remain untracked.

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
