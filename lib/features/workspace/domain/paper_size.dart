import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gryd/core/constants/paper_presets.dart';

part 'paper_size.freezed.dart';
part 'paper_size.g.dart';

/// How the cropped source image is mapped onto the target paper dimensions.
enum FitMode {
  contain('Contain'),
  cover('Cover'),
  stretch('Stretch');

  const FitMode(this.label);
  final String label;
}

/// Target paper size configuration (original, ISO/US preset, or custom).
@freezed
abstract class PaperSizeConfig with _$PaperSizeConfig {
  const PaperSizeConfig._();

  const factory PaperSizeConfig({
    @Default(PaperPresets.originalId) String presetId,
    @Default(210.0) double customWidth,
    @Default(297.0) double customHeight,
    @Default(MeasurementUnit.mm) MeasurementUnit unit,
    @Default(300) int dpi,
    @Default(false) bool isLandscape,
    @Default(FitMode.contain) FitMode fitMode,
  }) = _PaperSizeConfig;

  factory PaperSizeConfig.fromJson(Map<String, dynamic> json) =>
      _$PaperSizeConfigFromJson(json);

  bool get isOriginal => presetId == PaperPresets.originalId;
  bool get isCustom => presetId == PaperPresets.customId;

  /// Resolves target pixel dimensions given the cropped image size.
  ({int width, int height}) resolvePixelSize({
    required int croppedWidth,
    required int croppedHeight,
  }) {
    if (isOriginal) {
      return (
        width: math.max(1, croppedWidth),
        height: math.max(1, croppedHeight),
      );
    }
    if (isCustom) {
      final wVal = isLandscape ? customHeight : customWidth;
      final hVal = isLandscape ? customWidth : customHeight;
      return (
        width: unit.toPixels(wVal, dpi),
        height: unit.toPixels(hVal, dpi),
      );
    }
    final preset = PaperPresets.byId(presetId);
    if (preset == null) {
      return (
        width: math.max(1, croppedWidth),
        height: math.max(1, croppedHeight),
      );
    }
    return preset.toPixels(dpi: dpi, landscape: isLandscape);
  }

  /// Target aspect ratio (`width / height`), or `null` when using Original.
  double? get targetAspectRatio {
    if (isOriginal) return null;
    if (isCustom) {
      final wVal = isLandscape ? customHeight : customWidth;
      final hVal = isLandscape ? customWidth : customHeight;
      if (wVal <= 0 || hVal <= 0) return null;
      return wVal / hVal;
    }
    final preset = PaperPresets.byId(presetId);
    if (preset == null) return null;
    return isLandscape
        ? (preset.heightMm / preset.widthMm)
        : preset.portraitAspectRatio;
  }

  /// Display label for UI summaries.
  String get displayName {
    if (isOriginal) return 'Original';
    final orient = isLandscape ? 'Landscape' : 'Portrait';
    if (isCustom) {
      final w = isLandscape ? customHeight : customWidth;
      final h = isLandscape ? customWidth : customHeight;
      final fmtW = w % 1 == 0 ? w.toInt().toString() : w.toStringAsFixed(1);
      final fmtH = h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);
      return 'Custom ($fmtW×$fmtH ${unit.symbol})';
    }
    final preset = PaperPresets.byId(presetId);
    if (preset == null) return 'Original';
    return '${preset.name} · $orient · $dpi DPI';
  }
}
