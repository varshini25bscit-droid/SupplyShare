import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:supplyshare/constants/app_strings.dart';
import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/screens/auth/login_screen.dart';
import 'package:supplyshare/screens/home/home_screen.dart';
import 'package:supplyshare/theme/app_theme.dart';

void main() {
  testWidgets(
    'LoginScreen validates email/password, toggles password visibility, and navigates',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Empty submission shows validation errors
      await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginButton));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      // Invalid email & short password
      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.emailLabel),
        'invalid-email',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.passwordLabel),
        '123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginButton));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters.'),
        findsOneWidget,
      );

      // Toggle show/hide password
      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Valid submission navigates to HomeScreen with signed-in badge
      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.emailLabel),
        'alex@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.passwordLabel),
        'secret123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginButton));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('alex@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'HomeScreen real-time search filters supplies/activities/resources and clears cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: HomeScreen(storage: InMemoryLocalStorage()),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.widgetWithText(
        TextField,
        AppStrings.homeSearchHint,
      );
      expect(searchField, findsOneWidget);

      // Search for an existing checklist activity
      await tester.enterText(searchField, 'Flashlight');
      await tester.pumpAndSettle();

      expect(find.text('Search Results (1)'), findsOneWidget);
      expect(find.text('Flashlight and spare batteries'), findsWidgets);

      // Unmatched query shows friendly empty state
      await tester.enterText(searchField, 'zzzznotfound');
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noSearchResultsTitle), findsOneWidget);

      // Clear button restores default state
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noSearchResultsTitle), findsNothing);
    },
  );

  testWidgets(
    'HomeScreen navigates to LoginScreen and updates signed-in user',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: HomeScreen(storage: InMemoryLocalStorage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.loginButton));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.emailLabel),
        'user@supplyshare.app',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, AppStrings.passwordLabel),
        'pass1234',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.loginButton));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('user@supplyshare.app'), findsOneWidget);
    },
  );
}
