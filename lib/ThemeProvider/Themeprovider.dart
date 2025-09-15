import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveTheme();
    notifyListeners();
  }

  void _loadTheme() async {
    var box = await Hive.openBox('settings');
    _isDarkMode = box.get('isDarkMode', defaultValue: false);
    notifyListeners();
  }

  void _saveTheme() async {
    var box = await Hive.openBox('settings');
    box.put('isDarkMode', _isDarkMode);
  }
}
