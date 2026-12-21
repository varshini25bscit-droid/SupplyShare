import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "app_routes.dart";
import "core/constants/app_constants.dart";
import "core/theme/app_theme.dart";
import "data/repositories/local_assessment_repository.dart";
import "data/repositories/local_checklist_repository.dart";
import "data/repositories/local_settings_repository.dart";
import "data/services/storage_service.dart";
import "screens/assessment/assessment_screen.dart";
import "screens/assessment/assessment_wizard_screen.dart";
import "screens/assessment/pre_submit_review_screen.dart";
import "screens/guides/guides_screen.dart";
import "screens/history/history_screen.dart";
import "screens/results/results_report_screen.dart";
import "screens/settings/settings_screen.dart";
import "screens/shell/app_shell.dart";
import "state/app_state.dart";
import "state/assessment_state.dart";
import "state/checklist_state.dart";

class SupplyShareApp extends StatelessWidget {
  const SupplyShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: appState.themeMode,
      initialRoute: AppRoutes.home,
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child ?? const SizedBox.shrink(),
      ),
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case AppRoutes.home:
        page = const AppShell();
        break;
      case AppRoutes.assessmentWizard:
        final args = settings.arguments as AssessmentWizardArgs?;
        page = AssessmentWizardScreen(sessionId: args?.sessionId, initialIndex: args?.initialIndex);
        break;
      case AppRoutes.preSubmitReview:
        final args = settings.arguments as PreSubmitReviewArgs?;
        page = PreSubmitReviewScreen(sessionId: args?.sessionId);
        break;
      case AppRoutes.resultsReport:
        page = const ResultsReportScreen();
        break;
      case AppRoutes.guideDetail:
        final args = settings.arguments as GuideDetailArgs?;
        page = GuideDetailScreen(guideId: args?.guideId);
        break;
      case AppRoutes.snapshotDetail:
        final args = settings.arguments as SnapshotDetailArgs?;
        page = SnapshotDetailScreen(sessionId: args?.sessionId);
        break;
      case AppRoutes.settings:
        page = const SettingsScreen();
        break;
      default:
        page = const AppShell();
    }
    return MaterialPageRoute(settings: settings, builder: (_) => page);
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final settingsRepo = LocalSettingsRepository(storage);
  final assessmentRepo = LocalAssessmentRepository(storage);
  final checklistRepo = LocalChecklistRepository(storage);

  final appState = AppState(settingsRepo);
  await appState.load();
  final assessmentState = AssessmentState(
    assessmentRepo: assessmentRepo,
    checklistRepo: checklistRepo,
    settingsRepo: settingsRepo,
  );
  await assessmentState.loadDraft();
  final checklistState = ChecklistState(repo: checklistRepo);
  await checklistState.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: assessmentState),
        ChangeNotifierProvider.value(value: checklistState),
      ],
      child: const SupplyShareApp(),
    ),
  );
}
