// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EditState _$EditStateFromJson(Map<String, dynamic> json) => _EditState(
  sourcePath: json['sourcePath'] as String?,
  sourceMetadata: json['sourceMetadata'] == null
      ? null
      : SourceMetadata.fromJson(json['sourceMetadata'] as Map<String, dynamic>),
  rotationDegrees: (json['rotationDegrees'] as num?)?.toDouble() ?? 0.0,
  cropRect: json['cropRect'] == null
      ? NormalizedRect.full
      : NormalizedRect.fromJson(json['cropRect'] as Map<String, dynamic>),
  targetPaperSize: json['targetPaperSize'] == null
      ? const PaperSizeConfig()
      : PaperSizeConfig.fromJson(
          json['targetPaperSize'] as Map<String, dynamic>,
        ),
  isBlackAndWhite: json['isBlackAndWhite'] as bool? ?? false,
  gridConfig: json['gridConfig'] == null
      ? const GridConfig()
      : GridConfig.fromJson(json['gridConfig'] as Map<String, dynamic>),
  keepScreenAwake: json['keepScreenAwake'] as bool? ?? false,
);

Map<String, dynamic> _$EditStateToJson(_EditState instance) =>
    <String, dynamic>{
      'sourcePath': instance.sourcePath,
      'sourceMetadata': instance.sourceMetadata?.toJson(),
      'rotationDegrees': instance.rotationDegrees,
      'cropRect': instance.cropRect.toJson(),
      'targetPaperSize': instance.targetPaperSize.toJson(),
      'isBlackAndWhite': instance.isBlackAndWhite,
      'gridConfig': instance.gridConfig.toJson(),
      'keepScreenAwake': instance.keepScreenAwake,
    };
