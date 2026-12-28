import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/theme/app_theme.dart';
import 'package:supplyshare/widgets/common/error_banner.dart';

class _FailingLocalStorage implements LocalStorage {
  bool shouldFail = true;

  @override
  Future<void> clearAll() async {
    if (shouldFail) throw StateError('disk error');
  }

  @override
  Future<void> delete(String key) async {
    if (shouldFail) throw StateError('disk error');
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    if (shouldFail) throw StateError('read error');
    return null;
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> data) async {
    if (shouldFail) throw StateError('write error');
  }
}

void main() {
  testWidgets('HomeScreen shows ErrorBanner on storage failure and recovers on retry',
      (WidgetTester tester) async {
    final storage = _FailingLocalStorage();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(storage: storage),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(
      find.text('Could not load saved offline data. Using in-memory session.'),
      findsOneWidget,
    );

    storage.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorBanner), findsNothing);
  });
}
