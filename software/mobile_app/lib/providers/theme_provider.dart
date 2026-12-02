import 'package:flutter/material.dart';

import '../services/local_storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final LocalStorageService _storage;
  bool _isDark = true;

  bool get isDark => _isDark;

  void loadTheme() {
    _isDark = _storage.getString('theme') != 'light';
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    await _storage.saveString('theme', _isDark ? 'dark' : 'light');
    notifyListeners();
  }
}