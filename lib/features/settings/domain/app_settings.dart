import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

/// User theme choice including optional pure-black AMOLED mode.
enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark'),
  amoled('AMOLED Black');

  const AppThemeMode(this.label);
  final String label;
}

/// Persisted offline preferences stored locally via `shared_preferences`.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(true) bool useDynamicColor,
    @Default(false) bool defaultKeepScreenAwake,
    @Default(GridConfig()) GridConfig defaultGridConfig,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}
