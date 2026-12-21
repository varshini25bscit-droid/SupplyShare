import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:provider/provider.dart";
import "package:supply_share/app.dart";
import "package:supply_share/app_routes.dart";
import "package:supply_share/data/repositories/local_assessment_repository.dart";
import "package:supply_share/data/repositories/local_checklist_repository.dart";
import "package:supply_share/data/repositories/local_settings_repository.dart";
import "package:supply_share/data/seed/seed_data.dart";
import "package:supply_share/data/services/storage_service.dart";
import "package:supply_share/domain/models/models.dart";
import "package:supply_share/state/app_state.dart";
import "package:supply_share/state/assessment_state.dart";
import "package:supply_share/state/checklist_state.dart";

class FakeWidgetStorage extends StorageService {
  final Map<String, Map<String, dynamic>> store = {};

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final value = store[key];
    if (value == null) return null;
    return Map<String, dynamic>.from(value);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    store[key] = Map<String, dynamic>.from(value);
  }

  @override
  Future<void> remove(String key) async {
    store.remove(key);
  }

  @override
  Future<void> clearAll() async {
    store.clear();
  }
}

class WidgetHarness {
  late final FakeWidgetStorage storage;
  late final AppState appState;
  late final AssessmentState assessmentState;
  late final ChecklistState checklistState;

  WidgetHarness() {
    storage = FakeWidgetStorage();
    final settingsRepo = LocalSettingsRepository(storage);
    final assessmentRepo = LocalAssessmentRepository(storage);
    final checklistRepo = LocalChecklistRepository(storage);
    appState = AppState(settingsRepo);
    assessmentState = AssessmentState(
      assessmentRepo: assessmentRepo,
      checklistRepo: checklistRepo,
      settingsRepo: settingsRepo,
    );
    checklistState = ChecklistState(repo: checklistRepo);
  }

  Future<void> initialize() async {
    await appState.load();
    await assessmentState.loadDraft();
    await checklistState.load();
  }

  Future<void> completeAssessmentInState() async {
    await assessmentState.loadDraft();
    await assessmentState.setTitle("Widget Journey Assessment");
    for (final question in SeedData.questions) {
      await assessmentState.setAnswer(question.id, AnswerValue.no);
    }
    await assessmentState.completeAssessment();
    await checklistState.load();
  }

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: appState),
          ChangeNotifierProvider.value(value: assessmentState),
          ChangeNotifierProvider.value(value: checklistState),
        ],
        child: const SupplyShareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

WidgetHarness _newHarness() => WidgetHarness();

Future<WidgetHarness> _pumpApp(WidgetTester tester) async {
  final harness = _newHarness();
  await harness.initialize();
  await harness.pump(tester);
  return harness;
}

Future<WidgetHarness> _pumpCompletedApp(WidgetTester tester) async {
  final harness = _newHarness();
  await harness.initialize();
  await harness.completeAssessmentInState();
  await harness.pump(tester);
  return harness;
}

Finder _tab(String label) {
  return find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
}

Finder _chip(String label) {
  return find.ancestor(of: find.text(label), matching: find.byType(FilterChip));
}

Finder _field({String? label, String? hint}) {
  return find.byWidgetPredicate((widget) {
    if (widget is! TextField) return false;
    if (label != null && widget.decoration?.labelText == label) return true;
    if (hint != null && widget.decoration?.hintText == hint) return true;
    return false;
  });
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(_tab(label));
  await tester.pumpAndSettle();
}

Future<void> _pushRoute(WidgetTester tester, String route) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.pushNamed(route);
  await tester.pumpAndSettle();
}

Future<void> _answerEveryQuestionNo(WidgetTester tester) async {
  for (var i = 0; i < SeedData.questions.length; i++) {
    await tester.tap(find.text("No"));
    await tester.pumpAndSettle();
    final isLast = i == SeedData.questions.length - 1;
    await tester.tap(find.text(isLast ? "Review" : "Next"));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets("starting an assessment, selecting answers, navigating pillars, and reviewing", (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text("Start assessment"));
    await tester.pumpAndSettle();

    expect(find.text(SeedData.questions.first.prompt), findsOneWidget);
    await tester.tap(find.text("Yes"));
    await tester.pumpAndSettle();
    expect(find.text("1/32"), findsOneWidget);

    final hygieneTitle = SeedData.pillars[1].title;
    await tester.ensureWidgetVisible(find.text(hygieneTitle));
    await tester.tap(_chip(hygieneTitle));
    await tester.pumpAndSettle();
    expect(find.text(SeedData.questions[5].prompt), findsOneWidget);

    await tester.tap(find.text("Previous"));
    await tester.pumpAndSettle();
    expect(find.text(SeedData.questions[4].prompt), findsOneWidget);

    final contingencyTitle = SeedData.pillars.last.title;
    await tester.ensureWidgetVisible(find.text(contingencyTitle));
    await tester.tap(_chip(contingencyTitle));
    await tester.pumpAndSettle();
    expect(find.text(SeedData.questions[28].prompt), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text("Next"));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text("Review"));
    await tester.pumpAndSettle();

    expect(find.text("Pre-submit review"), findsOneWidget);
    expect(find.text("Answered 1 of 32"), findsOneWidget);
  });

  testWidgets("completing an assessment and viewing prioritized missing actions", (tester) async {
    final harness = await _pumpApp(tester);

    await tester.tap(find.text("Start assessment"));
    await tester.pumpAndSettle();
    await _answerEveryQuestionNo(tester);

    expect(find.text("Pre-submit review"), findsOneWidget);
    expect(find.text("Answered 32 of 32"), findsOneWidget);

    await tester.tap(find.text("Submit & view results"));
    await tester.pumpAndSettle();

    expect(find.textContaining("Results —"), findsOneWidget);
    expect(find.text("Missing actions"), findsOneWidget);
    expect(find.text("Critical"), findsAtLeastNWidgets(1));
    expect(find.text(SeedData.questions.first.prompt), findsOneWidget);
    expect(find.textContaining("Save All Missing Actions to Checklist (32)"), findsOneWidget);
    expect(harness.assessmentState.session?.status, AssessmentStatus.completed);
  });

  testWidgets("saving missing actions to the follow-up checklist and checking off items", (tester) async {
    final harness = await _pumpCompletedApp(tester);
    final firstGapTitle = harness.assessmentState.session!.summarySnapshot!.gaps.first.title;

    await _pushRoute(tester, AppRoutes.resultsReport);
    await tester.tap(find.textContaining("Save All Missing Actions to Checklist"));
    await tester.pumpAndSettle();

    expect(find.textContaining("Saved 32 action(s) to your checklist."), findsOneWidget);
    expect(harness.checklistState.items.length, 32);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    await tester.pumpAndSettle();
    await _openTab(tester, "Checklist");

    expect(find.text("Follow-Up Checklist"), findsOneWidget);
    expect(find.text(firstGapTitle), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(harness.checklistState.items.any((item) => item.isCompleted), isTrue);
  });

  testWidgets("adding a custom checklist item and filtering by priority/status", (tester) async {
    final harness = await _pumpApp(tester);
    await _openTab(tester, "Checklist");

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(_field(label: "Title"), "Custom water plan");
    await tester.tap(find.byType(DropdownButtonFormField<ChecklistPriority>));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(DropdownMenuItem<ChecklistPriority>),
      matching: find.text("Critical"),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Add item"));
    await tester.pumpAndSettle();

    expect(find.text("Custom water plan"), findsOneWidget);
    expect(harness.checklistState.items.single.priority, ChecklistPriority.critical);

    await tester.tap(_chip("Critical"));
    await tester.pumpAndSettle();
    expect(find.text("Custom water plan"), findsOneWidget);

    await tester.tap(_chip("Done"));
    await tester.pumpAndSettle();
    expect(find.text("Custom water plan"), findsNothing);

    await tester.tap(_chip("Open"));
    await tester.pumpAndSettle();
    expect(find.text("Custom water plan"), findsOneWidget);
  });

  testWidgets("filtering/searching resource guides and toggling theme mode", (tester) async {
    final harness = await _pumpApp(tester);
    await _openTab(tester, "Guides");

    await tester.enterText(
      _field(hint: "Search guides, tags, or steps"),
      "allergy",
    );
    await tester.pumpAndSettle();
    expect(find.text("Allergy-Safe Distribution"), findsOneWidget);

    await tester.tap(_chip("Action"));
    await tester.pumpAndSettle();
    expect(find.text("Allergy-Safe Distribution"), findsOneWidget);

    await tester.tap(_chip("Prevention"));
    await tester.pumpAndSettle();
    expect(find.text("Allergy-Safe Distribution"), findsNothing);
    expect(find.text("No guides match this search."), findsOneWidget);

    await tester.tap(find.byTooltip("Settings"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Dark"));
    await tester.pumpAndSettle();

    expect(harness.appState.themeMode, ThemeMode.dark);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
  });
}
