import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/app.dart';
import 'package:supplyshare/constants/app_constants.dart';
import 'package:supplyshare/constants/app_strings.dart';
import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/assessment/assessment_history_screen.dart';
import 'package:supplyshare/screens/assessment/assessment_screen.dart';
import 'package:supplyshare/screens/checklist/checklist_screen.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/screens/onboarding/onboarding_screen.dart';
import 'package:supplyshare/screens/supplies/supplies_screen.dart';
import 'package:supplyshare/screens/tips/tips_screen.dart';
import 'package:supplyshare/theme/app_colors.dart';
import 'package:supplyshare/theme/app_theme.dart';
import 'package:supplyshare/widgets/common/supply_share_logo.dart';
import 'package:supplyshare/widgets/onboarding/onboarding_illustration.dart';

void main() {
  test('AppTheme uses navy blue, light blue, and white palette', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    expect(light.colorScheme.primary, AppColors.navy);
    expect(light.colorScheme.secondary, AppColors.lightBlue);
    expect(light.colorScheme.surface, AppColors.white);
    expect(light.useMaterial3, isTrue);

    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(dark.colorScheme.secondary, AppColors.lightBlue);
  });

  testWidgets(
    'SplashScreen displays brand lockup and navigates to OnboardingScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SupplyShareApp());
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(SupplyShareLogo), findsOneWidget);
      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppStrings.appTagline), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.pump(AppConstants.splashDuration);
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);
      expect(find.byType(OnboardingIllustration), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'OnboardingScreen steps through all 3 illustrated screens to HomeScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SupplyShareApp());
      await tester.pump(AppConstants.splashDuration);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.onboardingTitle2), findsOneWidget);
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.onboardingTitle3), findsOneWidget);
      await tester.tap(find.text(AppStrings.getStarted));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'HomeScreen dashboard buttons navigate and update readiness live',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: HomeScreen(storage: InMemoryLocalStorage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.heroTitle), findsOneWidget);
      expect(find.text(AppStrings.readinessHeading), findsOneWidget);
      expect(find.text(AppStrings.checklistHeading), findsNWidgets(2));
      expect(find.text(AppStrings.navigationHeading), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);

      // Open Preparedness Assessment via hero button & save 2/5 checked (40%)
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.startAssessment));
      await tester.pumpAndSettle();
      expect(find.byType(AssessmentScreen), findsOneWidget);

      await tester.tap(find.text('Clean drinking water reserve'));
      await tester.tap(find.text('First-aid supplies ready'));
      await tester.tap(find.text('Lighting & backup power'));
      await tester.pumpAndSettle();
      expect(find.text('60% Ready'), findsOneWidget);

      await tester.ensureVisible(find.text(AppStrings.saveAssessment));
      await tester.tap(find.text(AppStrings.saveAssessment));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);

      // Open Assessment History from AppBar and verify saved 60% record
      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AssessmentHistoryScreen), findsOneWidget);
      expect(find.text('60% Ready'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Recommendations via Top Priority View All
      await tester.ensureVisible(find.text(AppStrings.viewAll).first);
      await tester.tap(find.text(AppStrings.viewAll).first);
      await tester.pumpAndSettle();
      expect(find.text('Priority Recommendations'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Saved Checklist via View All
      await tester.ensureVisible(find.text(AppStrings.viewAll).last);
      await tester.tap(find.text(AppStrings.viewAll).last);
      await tester.pumpAndSettle();
      expect(find.byType(ChecklistScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Shared Supplies navigation card
      await tester.ensureVisible(find.text(AppStrings.navSuppliesTitle));
      await tester.tap(find.text(AppStrings.navSuppliesTitle));
      await tester.pumpAndSettle();
      expect(find.byType(SuppliesScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Readiness Tips navigation card
      await tester.ensureVisible(find.text(AppStrings.navTipsTitle));
      await tester.tap(find.text(AppStrings.navTipsTitle));
      await tester.pumpAndSettle();
      expect(find.byType(TipsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in const [
    Size(320, 640), // Compact Android phone
    Size(390, 844), // Standard Android phone
    Size(840, 1200), // Android tablet
  ]) {
    testWidgets(
      'splash -> onboarding -> home dashboard renders cleanly at ${size.width.toInt()}x${size.height.toInt()}',
      (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const SupplyShareApp());
        await tester.pump(AppConstants.splashDuration);
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(AppStrings.skip));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text(AppConstants.appName), findsOneWidget);
        expect(find.text(AppStrings.heroTitle), findsOneWidget);
        expect(find.text(AppStrings.readinessHeading), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
