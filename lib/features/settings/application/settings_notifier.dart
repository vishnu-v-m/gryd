import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/features/settings/domain/app_settings.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _settingsPrefsKey = 'artist_sketch_grid_settings_v1';

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _loadFromPrefs();
    return const AppSettings();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_settingsPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      state = AppSettings.fromJson(decoded);
    } catch (_) {
      // Corrupt or unavailable preferences safely fall back to defaults.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsPrefsKey, jsonEncode(state.toJson()));
    } catch (_) {}
  }

  void setThemeMode(AppThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _persist();
  }

  void setUseDynamicColor(bool value) {
    state = state.copyWith(useDynamicColor: value);
    _persist();
  }

  void setDefaultKeepScreenAwake(bool value) {
    state = state.copyWith(defaultKeepScreenAwake: value);
    _persist();
  }

  void setDefaultGridConfig(GridConfig config) {
    state = state.copyWith(defaultGridConfig: config);
    _persist();
  }
}
