import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/constants/app_strings.dart';
import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/theme/app_theme.dart';

void main() {
  testWidgets('HomeScreen persists assessment score across widget rebuilds',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorage();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(storage: storage),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('40%'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.startAssessment),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clean drinking water reserve'));
    await tester.tap(find.text('First-aid supplies ready'));
    await tester.tap(find.text('Lighting & backup power'));
    await tester.ensureVisible(find.text('Non-perishable food staples'));
    await tester.tap(find.text('Non-perishable food staples'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppStrings.saveAssessment));
    await tester.tap(find.text(AppStrings.saveAssessment));
    await tester.pumpAndSettle();

    expect(find.text('80%'), findsOneWidget);

    // Simulate app restart with the same LocalStorage instance.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(storage: storage),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('80%'), findsOneWidget);
  });
}
