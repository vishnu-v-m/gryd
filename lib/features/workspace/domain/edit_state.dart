import 'dart:ui' show Size;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';

part 'edit_state.freezed.dart';
part 'edit_state.g.dart';

/// Complete immutable, non-destructive editing snapshot pushed onto Undo/Redo.
@freezed
abstract class EditState with _$EditState {
  const EditState._();

  const factory EditState({
    String? sourcePath,
    SourceMetadata? sourceMetadata,
    @Default(0.0) double rotationDegrees,
    @Default(NormalizedRect.full) NormalizedRect cropRect,
    @Default(PaperSizeConfig()) PaperSizeConfig targetPaperSize,
    @Default(false) bool isBlackAndWhite,
    @Default(GridConfig()) GridConfig gridConfig,
    @Default(false) bool keepScreenAwake,
  }) = _EditState;

  factory EditState.fromJson(Map<String, dynamic> json) =>
      _$EditStateFromJson(json);

  bool get hasImage => sourcePath != null && sourceMetadata != null;

  /// Effective rotated image dimensions (before cropping).
  ({double width, double height}) get rotatedImageSize {
    final meta = sourceMetadata;
    if (meta == null) return (width: 0, height: 0);
    final base = meta.swapsDimensions
        ? (w: meta.height.toDouble(), h: meta.width.toDouble())
        : (w: meta.width.toDouble(), h: meta.height.toDouble());
    final rotated = CoordinateMath.rotatedBoundingSize(
      Size(base.w, base.h),
      rotationDegrees,
    );
    return (width: rotated.width, height: rotated.height);
  }

  /// Effective cropped dimensions in source pixel units.
  ({int width, int height}) get croppedPixelSize {
    final rotated = rotatedImageSize;
    if (rotated.width <= 0 || rotated.height <= 0) {
      return (width: 0, height: 0);
    }
    return (
      width: (rotated.width * cropRect.width).round().clamp(1, 65536),
      height: (rotated.height * cropRect.height).round().clamp(1, 65536),
    );
  }

  /// Effective output pixel dimensions after applying target paper size preset.
  ({int width, int height}) get outputPixelSize {
    final cropped = croppedPixelSize;
    if (cropped.width <= 0 || cropped.height <= 0) {
      return (width: 0, height: 0);
    }
    return targetPaperSize.resolvePixelSize(
      croppedWidth: cropped.width,
      croppedHeight: cropped.height,
    );
  }

  /// Active output aspect ratio (`width / height`).
  double get outputAspectRatio {
    final size = outputPixelSize;
    if (size.width <= 0 || size.height <= 0) return 1.0;
    return size.width / size.height;
  }

  /// Effective major grid row count respecting [GridDivisionMode].
  int get effectiveMajorCountY {
    if (gridConfig.divisionMode == GridDivisionMode.squareCells) {
      return CoordinateMath.squareRowsForColumns(
        columns: gridConfig.majorCountX,
        aspectRatio: outputAspectRatio,
      );
    }
    return gridConfig.majorCountY.clamp(1, 100);
  }
}
