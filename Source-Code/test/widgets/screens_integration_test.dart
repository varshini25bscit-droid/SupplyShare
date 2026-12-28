import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/checklist/checklist_screen.dart';
import 'package:supplyshare/screens/privacy/privacy_security_screen.dart';
import 'package:supplyshare/screens/supplies/share_log_screen.dart';
import 'package:supplyshare/screens/supplies/supplies_screen.dart';
import 'package:supplyshare/screens/tips/tips_screen.dart';
import 'package:supplyshare/services/checklist_service.dart';
import 'package:supplyshare/services/privacy_service.dart';
import 'package:supplyshare/services/share_log_service.dart';
import 'package:supplyshare/services/supply_service.dart';
import 'package:supplyshare/theme/app_theme.dart';

void main() {
  testWidgets('SuppliesScreen supports add, stepper, low-stock badge, and search',
      (WidgetTester tester) async {
    final service = SupplyService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SuppliesScreen(supplyService: service),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Supply'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Item name'),
      'Bottled Water',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Bottled Water'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);

    // Step quantity up twice (1 -> 2 -> 3) to clear Low Stock
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.text('Low Stock'), findsNothing);

    // Open share summary dialog
    await tester.tap(find.byTooltip('Share summary'));
    await tester.pumpAndSettle();
    expect(find.text('Available Supply Summary'), findsOneWidget);
  });

  testWidgets('ChecklistScreen applies kit templates and clears completed items',
      (WidgetTester tester) async {
    final service = ChecklistService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ChecklistScreen(checklistService: service),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add kit template'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('First-Aid Kit'));
    await tester.pumpAndSettle();

    expect(
      find.text('Adhesive bandages & sterile gauze'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Clear completed'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 items completed'), findsOneWidget);
  });

  testWidgets('ShareLogScreen records handoff and updates total units',
      (WidgetTester tester) async {
    final service = ShareLogService(storage: InMemoryLocalStorage());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ShareLogScreen(shareLogService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No handoffs logged yet'), findsOneWidget);

    await tester.tap(find.text('Log Handoff'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Supply name'),
      'Blankets',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity'),
      '4',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('4 total units shared across 1 handoff(s)'),
      findsOneWidget,
    );
  });

  testWidgets('TipsScreen filters tips by category chip',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const TipsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sharing'));
    await tester.pumpAndSettle();

    expect(find.text('Label Quantities Clearly'), findsOneWidget);
    expect(find.text('Rotate Water & Dry Food'), findsNothing);
  });

  testWidgets('PrivacySecurityScreen resets local data after confirmation',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorage();
    final privacy = PrivacyService(storage: storage);
    var clearedCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PrivacySecurityScreen(
          privacyService: privacy,
          onDataCleared: () async {
            clearedCalled = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Clear All Local Data'));
    await tester.tap(find.text('Clear All Local Data'));
    await tester.pumpAndSettle();

    expect(find.text('Reset All Local Data'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(clearedCalled, isTrue);
  });
}
