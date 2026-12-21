# SupplyShare — Implementation Plan

## 1. Goal (restated)
**SupplyShare** helps households and small communities assess supply readiness for emergencies and everyday disruptions.
- **Statement**: A mobile/web app that guides users through a structured readiness check of essential supplies and produces clear, prioritized actions.
- **Outcome**: On open, a user can complete an assessment, see an overall readiness score with pillar breakdowns, identify gaps, and follow an actionable plan to improve prevention, readiness, and appropriate action. All data works offline on Android and Web.

## 2. Assessment Pillars
| Pillar | Focus | Example items |
|---|---|---|
| P1. Food & Water | Sustenance continuity | Drinking water (3-day supply), non-perishable food, infant/pet needs |
| P2. Health & Hygiene | Medical and sanitation readiness | First-aid kit, prescriptions, sanitation supplies, masks |
| P3. Safety & Tools | Protection and utility | Flashlight, batteries, whistle, fire extinguisher, basic tools |
| P4. Communication & Power | Info access and energy | Charged power bank, radio, emergency contacts, chargers |

## 3. Question Types
| Type | Input | Scoring behavior |
|---|---|---|
| Yes/No | Toggle (have / don't have) | 0 or full points |
| Quantity check | Numeric/stepper vs. recommended minimum | 0 / partial / full by threshold |
| Expiry/Freshness | Date or "checked recently" flag | full if current, partial if nearing, 0 if expired/unknown |
| Accessibility | "Can reach in <2 min?" (yes/no) | full or 0 (multiplier/bonus applied to item) |

Each question carries: `id`, `pillarId`, `text`, `type`, `weight` (1-3), `critical` (bool), `recommendedMin` (optional), `helpText`.

## 4. Scoring Formula
- **Question score**: `qScore = rawRatio * weight` where `rawRatio` is 0.0, 0.5, or 1.0 (type-dependent).
- **Pillar score**: `pillarPct = (sum(qScore) / sum(maxWeight)) * 100`, rounded to whole number.
- **Overall score**: `overallPct = weightedAvg(pillarPct_i, pillarWeight_i)`.
  - Default pillar weights: Food & Water 30%, Health & Hygiene 30%, Safety & Tools 20%, Communication & Power 20%.
- **Readiness band** (overall): 0-39 = Critical, 40-69 = Needs Work, 70-89 = Prepared, 90-100 = Ready.

## 5. Gap-Detection Rules
1. **Critical-missing gap**: any question with `critical=true` and `rawRatio == 0` -> flag as gap (priority at least High).
2. **Below-threshold gap**: pillarPct < 70 -> generate pillar gap with recommended actions.
3. **Expired/unknown gap**: expiry/freshness item expired or unknown -> gap with "replace/check" action.
4. **Inaccessible gap**: item present but not accessible -> gap with "relocate" action.
5. **Quantity shortfall**: quantity < recommendedMin -> gap showing deficit (e.g., "Need +4L water").

Gaps are deduped by `questionId` and sorted by priority then pillar.

## 6. Priority Tiers
| Tier | Meaning | Trigger examples | UI color token |
|---|---|---|---|
| Critical | Act now; safety/health risk | critical item missing, water/meds absent | error/red |
| High | Act this week | pillar < 40, expired critical supplies | orange |
| Medium | Act this month | pillar 40-69, quantity shortfall | amber |
| Low | Maintain/optimize | pillar 70-89, minor accessibility | green/blue |

## 7. Screen List & Bottom Navigation
| Screen | One-line purpose |
|---|---|
| Splash/Bootstrap | Loads local data and routes to Home. |
| Home (Dashboard) | Shows overall score, band, pillar cards, and top priority actions. |
| Assessment | Stepwise questionnaire by pillar with progress and save/resume. |
| Results | Detailed score breakdown, pillar charts/bars, readiness band. |
| Action Plan | Prioritized gap list with actions, mark-done, filter by tier. |
| Inventory | Local list of supplies with quantity/expiry status and quick edit. |
| Settings | Theme toggle, reset data, about/disclaimer, demo-data seed. |

**Bottom navigation (5 items):** Home | Assess | Plan | Inventory | Settings  
(Results reached from Home/Assess completion; also deep-linkable from Home score card.)

## 8. Offline-First Data Model & Persistence
**Models (Dart):**
- `Pillar` {id, name, icon, weight, description}
- `Question` {id, pillarId, text, type, weight, critical, recommendedMin, unit, helpText}
- `Answer` {questionId, value(num/bool/string/date), updatedAt}
- `AssessmentRun` {id, startedAt, completedAt, answers[], scores}
- `Gap` {id, questionId, pillarId, tier, title, action, resolved}
- `InventoryItem` {id, name, pillarId, quantity, unit, expiryDate, locationNote, updatedAt}

**Persistence (Android + Web compatible):**
- `shared_preferences` for small settings (theme mode, onboarding seen, last run id).
- JSON document storage for domain data (assessment runs, answers, inventory, gaps) via a `StorageService` abstraction.
- **v1 choice (low-risk, cross-platform):** `shared_preferences` JSON blobs for all domain data + in-memory state via `ChangeNotifier` providers. Minimal dependencies; works on Android/Web without native DB setup.
- Seed data: bundled `default_questions.dart` (const) for offline-first first run; no network required.

## 9. Material 3 Theme Tokens & `lib/` Structure
**Theme tokens (Material 3, light + dark):**
- ColorScheme: seed `#2E7D5B` (teal-green, readiness/safety) via `ColorScheme.fromSeed`.
- Light: surface/background neutral, primary seed-based, error `#BA1A1A`, tier colors mapped to semantic tokens.
- Dark: `ColorScheme.fromSeed(brightness: Brightness.dark)`.
- Typography: Material 3 default `TextTheme` with appBarTitle/titleLarge/labelLarge used consistently.
- Shape: rounded cards (radius 16), chips (radius 8), buttons stadium/rounded 12.
- Spacing: 8pt grid (8/12/16/24).
- Components: `NavigationBar`, `Card`, `FilledButton`, `OutlinedButton`, `LinearProgressIndicator`, `Chip`.

**Folder structure (`lib/`):**
```
lib/
  main.dart
  app.dart                      # MaterialApp, themeMode, router/home shell
  core/
    theme/app_theme.dart        # light/dark ThemeData + tokens
    constants/app_constants.dart
    utils/scoring.dart          # score/gap calculation (pure, testable)
    utils/formatters.dart
  models/
    pillar.dart
    question.dart
    answer.dart
    assessment_run.dart
    gap.dart
    inventory_item.dart
  data/
    seed/default_questions.dart # bundled offline question bank
    services/storage_service.dart
  state/
    app_state.dart              # ChangeNotifier: theme, data load/save
    assessment_state.dart       # answers, scoring, gaps
    inventory_state.dart
  screens/
    shell/app_shell.dart        # bottom NavigationBar + IndexedStack
    home/home_screen.dart
    assessment/assessment_screen.dart
    results/results_screen.dart
    plan/plan_screen.dart
    inventory/inventory_screen.dart
    settings/settings_screen.dart
  widgets/
    score_ring.dart
    pillar_card.dart
    gap_tile.dart
    question_card.dart
    section_header.dart
```

## 10. Phase -> Screenshot Mapping
| Phase | Deliverable | Screenshot |
|---|---|---|
| P1 (M1) | App shell, theme, bottom nav, seeded Home dashboard | `assets/screenshots/01-home-dashboard.png` |
| P2 (M2) | Assessment flow with question types and progress | `assets/screenshots/02-assessment.png` |
| P3 (M3) | Results screen with pillar breakdown and band | `assets/screenshots/03-results.png` |
| P4 (M4) | Action Plan with prioritized gaps and mark-done | `assets/screenshots/04-action-plan.png` |
| P5 (M5) | Inventory screen with add/edit/expiry status | `assets/screenshots/05-inventory.png` |
| P6 (M6) | Settings + dark mode + persisted state demo | `assets/screenshots/06-settings-dark.png` |

## 11. Verification Checkpoints
Per milestone (and final):
- `flutter analyze` -> 0 issues/errors.
- `flutter test` -> all tests pass (unit tests for scoring/gap logic; widget smoke test).
- Manual smoke run on Chrome (`flutter run -d chrome --web-port=8080`) and screenshot capture.
- Final: `flutter build apk --release` and `flutter build appbundle --release`; report sizes.

## 12. Risks, Assumptions, Out of Scope
**Risks**
- Flutter/Android toolchain missing on this machine (flutter/adb currently MISSING) may block build/run; mitigate by producing code + tests where possible and reporting blockers plainly.
- `shared_preferences` JSON blobs are fine for small data but not ideal for large datasets (acceptable for v1).
- Web screenshot capture depends on a visible, focused Chrome window.

**Assumptions**
- No login/auth required; single-user local data.
- "SupplyShare" interpreted as emergency-supply readiness (prevention/readiness/appropriate action) since no further domain spec was provided.
- Default question bank bundled (English) and editable only via inventory/answers, not a CMS.
- Android + Web are target platforms.

**Out of scope**
- No backend, sync, or multi-user accounts.
- No real-time alerts/push notifications.
- No map/GPS, barcode scanning, or external APIs.
- No medical/legal advice; app shows general preparedness guidance with a disclaimer.
- No iOS/desktop builds (unless requested).
