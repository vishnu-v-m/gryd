// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_size.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaperSizeConfig _$PaperSizeConfigFromJson(Map<String, dynamic> json) =>
    _PaperSizeConfig(
      presetId: json['presetId'] as String? ?? PaperPresets.originalId,
      customWidth: (json['customWidth'] as num?)?.toDouble() ?? 210.0,
      customHeight: (json['customHeight'] as num?)?.toDouble() ?? 297.0,
      unit:
          $enumDecodeNullable(_$MeasurementUnitEnumMap, json['unit']) ??
          MeasurementUnit.mm,
      dpi: (json['dpi'] as num?)?.toInt() ?? 300,
      isLandscape: json['isLandscape'] as bool? ?? false,
      fitMode:
          $enumDecodeNullable(_$FitModeEnumMap, json['fitMode']) ??
          FitMode.contain,
    );

Map<String, dynamic> _$PaperSizeConfigToJson(_PaperSizeConfig instance) =>
    <String, dynamic>{
      'presetId': instance.presetId,
      'customWidth': instance.customWidth,
      'customHeight': instance.customHeight,
      'unit': _$MeasurementUnitEnumMap[instance.unit]!,
      'dpi': instance.dpi,
      'isLandscape': instance.isLandscape,
      'fitMode': _$FitModeEnumMap[instance.fitMode]!,
    };

const _$MeasurementUnitEnumMap = {
  MeasurementUnit.mm: 'mm',
  MeasurementUnit.cm: 'cm',
  MeasurementUnit.inch: 'inch',
  MeasurementUnit.px: 'px',
};

const _$FitModeEnumMap = {
  FitMode.contain: 'contain',
  FitMode.cover: 'cover',
  FitMode.stretch: 'stretch',
};
