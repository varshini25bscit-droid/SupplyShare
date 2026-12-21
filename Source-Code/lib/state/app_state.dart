import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../data/repositories/repository_interfaces.dart";

enum ThemePref { system, light, dark }

class AppState extends ChangeNotifier {
  final SettingsRepository settingsRepo;
  ThemeMode _themeMode = ThemeMode.system;
  bool _loaded = false;

  AppState(this.settingsRepo);

  ThemeMode get themeMode => _themeMode;
  bool get loaded => _loaded;

  ThemePref get themePref {
    switch (_themeMode) {
      case ThemeMode.light:
        return ThemePref.light;
      case ThemeMode.dark:
        return ThemePref.dark;
      case ThemeMode.system:
        return ThemePref.system;
    }
  }

  Future<void> load() async {
    final s = await settingsRepo.load();
    _themeMode = s.darkMode ? ThemeMode.dark : ThemeMode.light;
    if (!s.hasSeenOnboarding && s.activeDraftSessionId == null && s.darkMode == false) {
      _themeMode = ThemeMode.system;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemePref(ThemePref pref) async {
    switch (pref) {
      case ThemePref.system:
        _themeMode = ThemeMode.system;
        break;
      case ThemePref.light:
        _themeMode = ThemeMode.light;
        break;
      case ThemePref.dark:
        _themeMode = ThemeMode.dark;
        break;
    }
    notifyListeners();
    final current = await settingsRepo.load();
    await settingsRepo.save(current.copyWith(
      darkMode: _themeMode == ThemeMode.dark,
      hasSeenOnboarding: true,
    ));
  }

  Future<void> resetAll() async {
    _themeMode = ThemeMode.system;
    _loaded = false;
    notifyListeners();
    await load();
  }
}
