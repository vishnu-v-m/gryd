// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grid_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GridConfig _$GridConfigFromJson(Map<String, dynamic> json) => _GridConfig(
  enabled: json['enabled'] as bool? ?? true,
  divisionMode:
      $enumDecodeNullable(_$GridDivisionModeEnumMap, json['divisionMode']) ??
      GridDivisionMode.squareCells,
  majorCountX: (json['majorCountX'] as num?)?.toInt() ?? 6,
  majorCountY: (json['majorCountY'] as num?)?.toInt() ?? 8,
  majorColorValue: (json['majorColorValue'] as num?)?.toInt() ?? 0xFFE53935,
  majorThickness: (json['majorThickness'] as num?)?.toDouble() ?? 1.5,
  majorOpacity: (json['majorOpacity'] as num?)?.toDouble() ?? 0.85,
  strokeMode:
      $enumDecodeNullable(_$GridStrokeModeEnumMap, json['strokeMode']) ??
      GridStrokeMode.screenSpace,
  subGridEnabled: json['subGridEnabled'] as bool? ?? false,
  subGridDivisions: (json['subGridDivisions'] as num?)?.toInt() ?? 5,
  subColorValue: (json['subColorValue'] as num?)?.toInt() ?? 0xFFE53935,
  subThickness: (json['subThickness'] as num?)?.toDouble() ?? 0.75,
  subOpacity: (json['subOpacity'] as num?)?.toDouble() ?? 0.4,
  autoFadeSubGrid: json['autoFadeSubGrid'] as bool? ?? true,
  showGridLabels: json['showGridLabels'] as bool? ?? false,
  showDiagonals: json['showDiagonals'] as bool? ?? false,
);

Map<String, dynamic> _$GridConfigToJson(_GridConfig instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'divisionMode': _$GridDivisionModeEnumMap[instance.divisionMode]!,
      'majorCountX': instance.majorCountX,
      'majorCountY': instance.majorCountY,
      'majorColorValue': instance.majorColorValue,
      'majorThickness': instance.majorThickness,
      'majorOpacity': instance.majorOpacity,
      'strokeMode': _$GridStrokeModeEnumMap[instance.strokeMode]!,
      'subGridEnabled': instance.subGridEnabled,
      'subGridDivisions': instance.subGridDivisions,
      'subColorValue': instance.subColorValue,
      'subThickness': instance.subThickness,
      'subOpacity': instance.subOpacity,
      'autoFadeSubGrid': instance.autoFadeSubGrid,
      'showGridLabels': instance.showGridLabels,
      'showDiagonals': instance.showDiagonals,
    };

const _$GridDivisionModeEnumMap = {
  GridDivisionMode.rowsAndColumns: 'rowsAndColumns',
  GridDivisionMode.squareCells: 'squareCells',
};

const _$GridStrokeModeEnumMap = {
  GridStrokeMode.screenSpace: 'screenSpace',
  GridStrokeMode.imageSpace: 'imageSpace',
};
