import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void setLight() {
    _themeMode = ThemeMode.light;
    notifyListeners();
  }

  void setDark() {
    _themeMode = ThemeMode.dark;
    notifyListeners();
  }

  void setSystem() {
    _themeMode = ThemeMode.system;
    notifyListeners();
  }

  void toggleTheme([bool? currentIsDark]) {
    final dark = currentIsDark ?? (_themeMode == ThemeMode.dark);
    _themeMode = dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

/// toggle them from UI
/// context.read<ThemeProvider>().setDark();
