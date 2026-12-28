import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/app.dart';
import 'package:supplyshare/constants/app_constants.dart';
import 'package:supplyshare/constants/app_strings.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/screens/onboarding/onboarding_screen.dart';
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

      // Slide 1: SupplyShare & Preparedness
      expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);
      expect(find.text(AppStrings.skip), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      // Slide 2: Responsible Supply Sharing
      expect(find.text(AppStrings.onboardingTitle2), findsOneWidget);
      expect(find.text(AppStrings.back), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      // Slide 3: Assessment Features
      expect(find.text(AppStrings.onboardingTitle3), findsOneWidget);
      expect(find.text(AppStrings.getStarted), findsOneWidget);

      await tester.tap(find.text(AppStrings.getStarted));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in const [
    Size(320, 640), // Compact Android phone
    Size(390, 844), // Standard Android phone
    Size(840, 1200), // Android tablet
  ]) {
    testWidgets(
      'splash -> onboarding -> home renders cleanly at ${size.width.toInt()}x${size.height.toInt()}',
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
        expect(find.text(AppStrings.setupReadyMessage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
