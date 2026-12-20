import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_config.freezed.dart';

/// Supported lossless and near-lossless export formats.
enum ExportFormat {
  png(
    label: 'PNG (Lossless)',
    extension: 'png',
    isLossless: true,
    description: 'Fast lossless export with crisp grid lines and zero artifacts',
  ),
  webpLossless(
    label: 'WebP (Lossless)',
    extension: 'webp',
    isLossless: true,
    description: 'Smallest lossless size (~30% smaller than PNG), slower on huge photos',
  ),
  bmp(
    label: 'BMP (Uncompressed)',
    extension: 'bmp',
    isLossless: true,
    description: 'Raw uncompressed bitmap for legacy workflows',
  ),
  jpeg(
    label: 'JPEG (High Quality)',
    extension: 'jpg',
    isLossless: false,
    description: 'Compact photo format; use 98–100% for crisp grid lines',
  );

  const ExportFormat({
    required this.label,
    required this.extension,
    required this.isLossless,
    required this.description,
  });

  final String label;
  final String extension;
  final bool isLossless;
  final String description;
}

/// Export stage emitted by the background worker isolate.
enum ExportStage {
  idle('Ready'),
  decoding('Decoding original image...'),
  transforming('Applying orientation, rotation & crop...'),
  resizing('Resizing to target paper dimensions...'),
  grayscale('Applying BT.709 grayscale...'),
  drawingGrid('Drawing precision vector grid...'),
  encoding('Encoding lossless output...'),
  saving('Saving file...'),
  completed('Export complete'),
  cancelled('Export cancelled'),
  failed('Export failed');

  const ExportStage(this.label);
  final String label;
}

/// Parameters controlling an export operation.
@freezed
abstract class ExportConfig with _$ExportConfig {
  const factory ExportConfig({
    @Default(ExportFormat.png) ExportFormat format,
    @Default(98) int jpegQuality,
    @Default(true) bool includeGrid,
    @Default(true) bool includeLabels,
    @Default(false) bool saveToGallery,
  }) = _ExportConfig;
}

/// Live progress snapshot emitted during background export.
@freezed
abstract class ExportProgress with _$ExportProgress {
  const ExportProgress._();

  const factory ExportProgress({
    @Default(ExportStage.idle) ExportStage stage,
    @Default(0.0) double fraction,
    String? message,
    String? outputPath,
    int? outputBytes,
    int? outputWidth,
    int? outputHeight,
    String? errorMessage,
  }) = _ExportProgress;

  bool get isRunning =>
      stage != ExportStage.idle &&
      stage != ExportStage.completed &&
      stage != ExportStage.cancelled &&
      stage != ExportStage.failed;
}
