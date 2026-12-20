import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'source_metadata.freezed.dart';
part 'source_metadata.g.dart';

/// Immutable metadata read from the source image header without full decode.
@freezed
abstract class SourceMetadata with _$SourceMetadata {
  const SourceMetadata._();

  const factory SourceMetadata({
    required int width,
    required int height,
    required String format,
    @Default(1) int exifOrientation,
    required int byteSize,
    String? colorSpace,
    String? fileName,
  }) = _SourceMetadata;

  factory SourceMetadata.fromJson(Map<String, dynamic> json) =>
      _$SourceMetadataFromJson(json);

  /// Whether EXIF orientation swaps width and height (orientations 5–8).
  bool get swapsDimensions => exifOrientation >= 5 && exifOrientation <= 8;

  /// Width after applying EXIF orientation.
  int get orientedWidth => swapsDimensions ? height : width;

  /// Height after applying EXIF orientation.
  int get orientedHeight => swapsDimensions ? width : height;

  /// Megapixels based on raw dimensions.
  double get megapixels => (width * height) / 1000000.0;
}

/// JSON-serializable normalized rectangle with coordinates in `[0.0..1.0]`.
@freezed
abstract class NormalizedRect with _$NormalizedRect {
  const NormalizedRect._();

  const factory NormalizedRect({
    @Default(0.0) double left,
    @Default(0.0) double top,
    @Default(1.0) double right,
    @Default(1.0) double bottom,
  }) = _NormalizedRect;

  static const full = NormalizedRect();

  factory NormalizedRect.fromJson(Map<String, dynamic> json) =>
      _$NormalizedRectFromJson(json);

  double get width => (right - left).clamp(0.0, 1.0);
  double get height => (bottom - top).clamp(0.0, 1.0);
  bool get isFull =>
      left <= 0.0001 && top <= 0.0001 && right >= 0.9999 && bottom >= 0.9999;

  Rect toRect() => Rect.fromLTRB(left, top, right, bottom);

  static NormalizedRect fromRect(Rect rect) => NormalizedRect(
        left: rect.left.clamp(0.0, 1.0),
        top: rect.top.clamp(0.0, 1.0),
        right: rect.right.clamp(0.0, 1.0),
        bottom: rect.bottom.clamp(0.0, 1.0),
      );
}
