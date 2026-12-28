import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/theme/app_theme.dart';
import 'package:supplyshare/widgets/common/app_info_card.dart';
import 'package:supplyshare/widgets/common/supply_share_logo.dart';

void main() {
  testWidgets('key widgets expose semantic labels and meet touch targets',
      (WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: HomeScreen(storage: InMemoryLocalStorage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SupplyShareLogo), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('SupplyShare logo')), findsOneWidget);
      expect(find.byTooltip('Assessment History'), findsOneWidget);
      expect(find.byTooltip('Privacy & Security'), findsOneWidget);
      expect(find.byType(AppInfoCard), findsNWidgets(5));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });
}
