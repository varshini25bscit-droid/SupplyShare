# SupplyShare (`Source-Code/`)

SupplyShare is an offline-first Flutter Android application for preparedness assessment, responsible supply sharing, and essential checklist management.

## Features

- **Splash & Onboarding:** Animated navy/light-blue splash screen transitioning to three illustrated onboarding screens (Preparedness, Responsible Supply Sharing, Smart Assessment).
- **Login Screen (`LoginScreen`):** Material 3 sign-in form with email/password validation, show/hide password toggle, and dashboard navigation.
- **Home Dashboard & Real-Time Search:** Live readiness overview, real-time search box across supplies, activities, and resources (`Search supplies, resources and activities...`), quick-add saved checklist, priority recommendations banner, and responsive navigation cards for phones and tablets.
- **Preparedness Assessment & History:** 5-category assessment with live scoring, trend comparison, and offline history tracking.
- **Priority Recommendations:** Automatic action items ranked by urgency from assessment gaps, pending checklist items, and low-stock supplies.
- **Shared Supplies & Share Log:** Category/condition tagging, debounced search, quantity steppers, low-stock alerts, clipboard summary export, and handoff logging.
- **Checklist Templates & Filters:** Kit templates (72-Hour Essentials, First-Aid Kit, Power Outage Kit), priority/status filters, and batch completion clearing.
- **Offline Storage & Privacy Controls:** Local JSON persistence (`FileLocalStorage`), non-fatal error recovery banner, and local data reset controls (`PrivacySecurityScreen`).

## Architecture (`lib/`)

```text
lib/
  app.dart                     # Root MaterialApp (light/dark Material 3 theme)
  main.dart                    # Entrypoint
  constants/                   # AppConstants, AppStrings
  data/
    repositories/              # SupplyRepository, ChecklistRepository
    storage/                   # LocalStorage (InMemoryLocalStorage, FileLocalStorage)
  models/                      # SupplyItem, ChecklistItem, AssessmentRecord, PriorityRecommendation, ShareLogEntry, PrivacyPreferences
  screens/                     # splash, onboarding, home, assessment, checklist, supplies, recommendations, tips, privacy
  services/                    # AssessmentService, ChecklistService, SupplyService, RecommendationService, ShareLogService, PrivacyService, Debouncer
  theme/                       # AppColors, AppTheme, AppTypography
  widgets/                     # Reusable UI components & illustrations
```

## Verification & Build

Run from `Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
