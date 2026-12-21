import 'dart:typed_data';

import 'package:gryd/features/export/domain/export_config.dart';

import 'web_export_worker_stub.dart'
    if (dart.library.js_interop) 'web_export_worker_web.dart' as impl;

/// Parameters passed to the Web Worker image exporter (`web/export_worker.js`).
class WebExportWorkerJob {
  const WebExportWorkerJob({
    required this.sourceBytes,
    required this.outputPath,
    required this.outputMimeType,
    required this.formatLabel,
    required this.jpegQuality,
    required this.rotationDegrees,
    required this.cropLeft,
    required this.cropTop,
    required this.cropRight,
    required this.cropBottom,
    required this.isOriginalPaper,
    required this.targetWidth,
    required this.targetHeight,
    required this.fitMode,
    required this.isBlackAndWhite,
    required this.drawGrid,
    required this.includeLabels,
    required this.cols,
    required this.rows,
    required this.majorColorValue,
    required this.majorOpacity,
    required this.majorThickness,
    required this.subGridEnabled,
    required this.subGridDivisions,
    required this.subColorValue,
    required this.subOpacity,
    required this.subThickness,
    required this.strokeModeIsImageSpace,
    required this.showDiagonals,
    required this.referenceViewportSize,
  });

  final Uint8List sourceBytes;
  final String outputPath;
  final String outputMimeType;
  final String formatLabel;
  final int jpegQuality;
  final double rotationDegrees;
  final double cropLeft;
  final double cropTop;
  final double cropRight;
  final double cropBottom;
  final bool isOriginalPaper;
  final int targetWidth;
  final int targetHeight;
  final String fitMode;
  final bool isBlackAndWhite;
  final bool drawGrid;
  final bool includeLabels;
  final int cols;
  final int rows;
  final int majorColorValue;
  final double majorOpacity;
  final double majorThickness;
  final bool subGridEnabled;
  final int subGridDivisions;
  final int subColorValue;
  final double subOpacity;
  final double subThickness;
  final bool strokeModeIsImageSpace;
  final bool showDiagonals;
  final double referenceViewportSize;
}

/// Platform-safe facade for offloading Web image export to a dedicated
/// browser Web Worker (`export_worker.js`).
abstract final class WebExportWorker {
  static bool get isSupported => impl.isWebExportWorkerSupported;

  /// Runs [job] in a Web Worker. Returns a cancel callback that terminates the
  /// worker immediately. Calls [onFallback] if the browser cannot execute the
  /// worker so the caller can fall back to the Dart pipeline.
  static void Function() run({
    required WebExportWorkerJob job,
    required void Function(ExportProgress progress) onProgress,
    required void Function(String reason) onFallback,
  }) =>
      impl.runWebExportWorker(
        job: job,
        onProgress: onProgress,
        onFallback: onFallback,
      );
}
