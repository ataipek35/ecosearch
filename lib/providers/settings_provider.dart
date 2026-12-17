import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  final PreferencesService _prefsService;

  ThemeMode _themeMode = ThemeMode.light;
  String _language = 'English';
  String _historyFilter = 'All';
  bool _loaded = false;

  SettingsProvider({PreferencesService? prefsService})
      : _prefsService = prefsService ?? PreferencesService() {
    loadSettings();
  }

  ThemeMode get themeMode => _themeMode;
  String get language => _language;
  String get historyFilter => _historyFilter;
  bool get isLoaded => _loaded;

  Future<void> loadSettings() async {
    try {
      _themeMode = await _prefsService.loadThemeMode();
      _language = await _prefsService.loadLanguage();
      _historyFilter = await _prefsService.loadHistoryFilter();
    } catch (_) {
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefsService.saveThemeMode(mode);
  }

  Future<void> setLanguage(String language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    await _prefsService.saveLanguage(language);
  }

  Future<void> setHistoryFilter(String filter) async {
    if (_historyFilter == filter) return;
    _historyFilter = filter;
    notifyListeners();
    await _prefsService.saveHistoryFilter(filter);
  }
}
