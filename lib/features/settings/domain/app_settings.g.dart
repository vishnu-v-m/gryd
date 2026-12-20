// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode:
      $enumDecodeNullable(_$AppThemeModeEnumMap, json['themeMode']) ??
      AppThemeMode.system,
  useDynamicColor: json['useDynamicColor'] as bool? ?? true,
  defaultKeepScreenAwake: json['defaultKeepScreenAwake'] as bool? ?? false,
  defaultGridConfig: json['defaultGridConfig'] == null
      ? const GridConfig()
      : GridConfig.fromJson(json['defaultGridConfig'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'themeMode': _$AppThemeModeEnumMap[instance.themeMode]!,
      'useDynamicColor': instance.useDynamicColor,
      'defaultKeepScreenAwake': instance.defaultKeepScreenAwake,
      'defaultGridConfig': instance.defaultGridConfig.toJson(),
    };

const _$AppThemeModeEnumMap = {
  AppThemeMode.system: 'system',
  AppThemeMode.light: 'light',
  AppThemeMode.dark: 'dark',
  AppThemeMode.amoled: 'amoled',
};
