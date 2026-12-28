import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/app.dart';
import 'package:supplyshare/constants/app_constants.dart';
import 'package:supplyshare/constants/app_strings.dart';
import 'package:supplyshare/theme/app_colors.dart';
import 'package:supplyshare/theme/app_theme.dart';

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

  for (final size in const [
    Size(320, 640), // Compact Android phone
    Size(390, 844), // Standard Android phone
    Size(840, 1200), // Android tablet
  ]) {
    testWidgets(
      'renders supplyshare home screen cleanly at ${size.width.toInt()}x${size.height.toInt()}',
      (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const SupplyShareApp());
        await tester.pumpAndSettle();

        expect(find.text(AppConstants.appName), findsOneWidget);
        expect(find.text(AppStrings.heroTitle), findsOneWidget);
        expect(find.text(AppStrings.setupReadyMessage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
