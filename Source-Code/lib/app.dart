import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'screens/home/home_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for the supplyshare application.
class SupplyShareApp extends StatelessWidget {
  const SupplyShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
