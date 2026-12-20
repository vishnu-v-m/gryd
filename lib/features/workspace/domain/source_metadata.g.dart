// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SourceMetadata _$SourceMetadataFromJson(Map<String, dynamic> json) =>
    _SourceMetadata(
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      format: json['format'] as String,
      exifOrientation: (json['exifOrientation'] as num?)?.toInt() ?? 1,
      byteSize: (json['byteSize'] as num).toInt(),
      colorSpace: json['colorSpace'] as String?,
      fileName: json['fileName'] as String?,
    );

Map<String, dynamic> _$SourceMetadataToJson(_SourceMetadata instance) =>
    <String, dynamic>{
      'width': instance.width,
      'height': instance.height,
      'format': instance.format,
      'exifOrientation': instance.exifOrientation,
      'byteSize': instance.byteSize,
      'colorSpace': instance.colorSpace,
      'fileName': instance.fileName,
    };

_NormalizedRect _$NormalizedRectFromJson(Map<String, dynamic> json) =>
    _NormalizedRect(
      left: (json['left'] as num?)?.toDouble() ?? 0.0,
      top: (json['top'] as num?)?.toDouble() ?? 0.0,
      right: (json['right'] as num?)?.toDouble() ?? 1.0,
      bottom: (json['bottom'] as num?)?.toDouble() ?? 1.0,
    );

Map<String, dynamic> _$NormalizedRectToJson(_NormalizedRect instance) =>
    <String, dynamic>{
      'left': instance.left,
      'top': instance.top,
      'right': instance.right,
      'bottom': instance.bottom,
    };
