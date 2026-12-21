import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:gryd/core/image_engine/exif_helper.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:gryd/core/utils/web_export_worker.dart';
import 'package:gryd/features/export/domain/export_config.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:image/image.dart' as img;

/// Handle representing an active background export isolate that can be cancelled.
class ExportTaskHandle {
  ExportTaskHandle({required this.progressStream, required this.cancel});

  final Stream<ExportProgress> progressStream;
  final void Function() cancel;
}

class _ExportIsolatePayload {
  const _ExportIsolatePayload({
    required this.sendPort,
    required this.editStateJson,
    required this.outputPath,
    required this.formatIndex,
    required this.jpegQuality,
    required this.includeGrid,
    required this.includeLabels,
    required this.referenceViewportSize,
  });

  final SendPort? sendPort;
  final Map<String, dynamic> editStateJson;
  final String outputPath;
  final int formatIndex;
  final int jpegQuality;
  final bool includeGrid;
  final bool includeLabels;
  final double referenceViewportSize;
}

/// Lossless background-isolate image exporter.
///
/// Always reads the original source image file directly from disk — never
/// screenshots the viewport — applies EXIF orientation, rotation, crop, paper
/// resize, optional BT.709 grayscale, vector grid + sub-grid + labels, and
/// encodes to PNG, lossless WebP, BMP, or high-quality JPEG.
abstract final class ImageExportService {
  static ExportTaskHandle startExport({
    required EditState editState,
    required ExportConfig config,
    required String outputPath,
    double referenceViewportSize = 800.0,
  }) {
    final controller = StreamController<ExportProgress>.broadcast();
    var isCancelled = false;

    if (!PlatformFileIo.supportsBackgroundIsolate) {
      final payload = _ExportIsolatePayload(
        sendPort: null,
        editStateJson: editState.toJson(),
        outputPath: outputPath,
        formatIndex: config.format.index,
        jpegQuality: config.jpegQuality,
        includeGrid: config.includeGrid,
        includeLabels: config.includeLabels,
        referenceViewportSize: referenceViewportSize,
      );

      void Function()? cancelWorker;

      void cleanupWeb() {
        cancelWorker = null;
        if (!controller.isClosed) {
          controller.close();
        }
      }

      void emitWebProgress(ExportProgress progress) {
        if (isCancelled || controller.isClosed) return;
        controller.add(progress);
        if (progress.stage == ExportStage.completed ||
            progress.stage == ExportStage.failed ||
            progress.stage == ExportStage.cancelled) {
          cleanupWeb();
        }
      }

      void cancelWeb() {
        if (isCancelled) return;
        isCancelled = true;
        cancelWorker?.call();
        if (!controller.isClosed) {
          controller.add(
            const ExportProgress(
              stage: ExportStage.cancelled,
              fraction: 0.0,
              message: 'Cancelled by user',
            ),
          );
        }
        cleanupWeb();
      }

      void runDartFallback() {
        unawaited(
          Future<void>.microtask(() async {
            await _exportWorkerWithCallback(
              payload,
              emitWebProgress,
              isCancelled: () => isCancelled,
              yieldToEventLoop: true,
            );
          }),
        );
      }

      // Use a dedicated Web Worker (OffscreenCanvas + createImageBitmap) for
      // lossless PNG and high-quality JPEG so the browser UI thread never hangs.
      final useWebWorker = WebExportWorker.isSupported &&
          editState.sourcePath != null &&
          (config.format == ExportFormat.png ||
              config.format == ExportFormat.jpeg);

      if (useWebWorker) {
        unawaited(
          _startWebWorkerExport(
            editState: editState,
            config: config,
            outputPath: outputPath,
            referenceViewportSize: referenceViewportSize,
            isCancelled: () => isCancelled,
            onCancelHandle: (fn) => cancelWorker = fn,
            onProgress: emitWebProgress,
            onFallback: (_) {
              if (!isCancelled) {
                runDartFallback();
              }
            },
          ),
        );
      } else {
        runDartFallback();
      }

      return ExportTaskHandle(
        progressStream: controller.stream,
        cancel: cancelWeb,
      );
    }

    final receivePort = ReceivePort();
    Isolate? isolate;

    void cleanup() {
      receivePort.close();
      if (!controller.isClosed) {
        controller.close();
      }
    }

    void cancel() {
      if (isCancelled) return;
      isCancelled = true;
      isolate?.kill(priority: Isolate.immediate);
      isolate = null;
      if (!controller.isClosed) {
        controller.add(
          const ExportProgress(
            stage: ExportStage.cancelled,
            fraction: 0.0,
            message: 'Cancelled by user',
          ),
        );
      }
      cleanup();
    }

    receivePort.listen((dynamic message) {
      if (isCancelled) return;
      if (message is Map<String, dynamic>) {
        final stage = ExportStage.values[message['stage'] as int];
        final progress = ExportProgress(
          stage: stage,
          fraction: (message['fraction'] as num?)?.toDouble() ?? 0.0,
          message: message['message'] as String?,
          outputPath: message['outputPath'] as String?,
          outputBytes: message['outputBytes'] as int?,
          outputWidth: message['outputWidth'] as int?,
          outputHeight: message['outputHeight'] as int?,
          errorMessage: message['errorMessage'] as String?,
        );
        if (!controller.isClosed) controller.add(progress);
        if (stage == ExportStage.completed || stage == ExportStage.failed) {
          isolate?.kill();
          isolate = null;
          cleanup();
        }
      }
    });

    final payload = _ExportIsolatePayload(
      sendPort: receivePort.sendPort,
      editStateJson: editState.toJson(),
      outputPath: outputPath,
      formatIndex: config.format.index,
      jpegQuality: config.jpegQuality,
      includeGrid: config.includeGrid,
      includeLabels: config.includeLabels,
      referenceViewportSize: referenceViewportSize,
    );

    Isolate.spawn(_exportWorker, payload).then(
      (spawned) {
        if (isCancelled) {
          spawned.kill(priority: Isolate.immediate);
        } else {
          isolate = spawned;
        }
      },
      onError: (Object error) {
        if (!isCancelled && !controller.isClosed) {
          controller.add(
            ExportProgress(
              stage: ExportStage.failed,
              errorMessage: error.toString(),
            ),
          );
          cleanup();
        }
      },
    );

    return ExportTaskHandle(
      progressStream: controller.stream,
      cancel: cancel,
    );
  }

  static void _emit(
    SendPort? port,
    ExportStage stage,
    double fraction, {
    String? message,
    String? outputPath,
    int? outputBytes,
    int? outputWidth,
    int? outputHeight,
    String? errorMessage,
  }) {
    if (port == null) return;
    port.send(<String, dynamic>{
      'stage': stage.index,
      'fraction': fraction,
      'message': message,
      'outputPath': outputPath,
      'outputBytes': outputBytes,
      'outputWidth': outputWidth,
      'outputHeight': outputHeight,
      'errorMessage': errorMessage,
    });
  }

  static String _mimeTypeFor(ExportFormat format) => switch (format) {
        ExportFormat.png => 'image/png',
        ExportFormat.webpLossless => 'image/webp',
        ExportFormat.bmp => 'image/bmp',
        ExportFormat.jpeg => 'image/jpeg',
      };

  static Future<void> _exportWorker(_ExportIsolatePayload payload) =>
      _exportWorkerWithCallback(
        payload,
        (progress) => _emit(
          payload.sendPort,
          progress.stage,
          progress.fraction,
          message: progress.message,
          outputPath: progress.outputPath,
          outputBytes: progress.outputBytes,
          outputWidth: progress.outputWidth,
          outputHeight: progress.outputHeight,
          errorMessage: progress.errorMessage,
        ),
      );

  static Future<void> _startWebWorkerExport({
    required EditState editState,
    required ExportConfig config,
    required String outputPath,
    required double referenceViewportSize,
    required bool Function() isCancelled,
    required void Function(void Function() cancelFn) onCancelHandle,
    required void Function(ExportProgress progress) onProgress,
    required void Function(String reason) onFallback,
  }) async {
    try {
      final sourcePath = editState.sourcePath;
      if (sourcePath == null) {
        onProgress(
          const ExportProgress(
            stage: ExportStage.failed,
            errorMessage: 'No source image',
          ),
        );
        return;
      }

      onProgress(
        ExportProgress(
          stage: ExportStage.decoding,
          fraction: 0.05,
          message: outputPath,
        ),
      );
      final sourceBytes = await PlatformFileIo.readAllBytes(sourcePath);
      if (isCancelled()) return;

      final target = editState.outputPixelSize;
      final outW = math.max(1, target.width);
      final outH = math.max(1, target.height);
      final aspect = outW / outH;
      final grid = editState.gridConfig;
      final cols = grid.majorCountX.clamp(1, 100);
      final rows = grid.divisionMode == GridDivisionMode.squareCells
          ? CoordinateMath.squareRowsForColumns(
              columns: cols,
              aspectRatio: aspect,
            )
          : grid.majorCountY.clamp(1, 100);
      final drawGrid = config.includeGrid && grid.enabled;

      final cancelFn = WebExportWorker.run(
        job: WebExportWorkerJob(
          sourceBytes: sourceBytes,
          outputPath: outputPath,
          outputMimeType: _mimeTypeFor(config.format),
          formatLabel: config.format.label,
          jpegQuality: config.jpegQuality.clamp(50, 100),
          rotationDegrees:
              CoordinateMath.normalizeDegrees(editState.rotationDegrees),
          cropLeft: editState.cropRect.left,
          cropTop: editState.cropRect.top,
          cropRight: editState.cropRect.right,
          cropBottom: editState.cropRect.bottom,
          isOriginalPaper: editState.targetPaperSize.isOriginal,
          targetWidth: outW,
          targetHeight: outH,
          fitMode: editState.targetPaperSize.fitMode.name,
          isBlackAndWhite: editState.isBlackAndWhite,
          drawGrid: drawGrid,
          includeLabels: config.includeLabels && grid.showGridLabels,
          cols: cols,
          rows: rows,
          majorColorValue: grid.majorColorValue,
          majorOpacity: grid.majorOpacity,
          majorThickness: grid.majorThickness,
          subGridEnabled: grid.subGridEnabled,
          subGridDivisions: grid.subGridDivisions,
          subColorValue: grid.subColorValue,
          subOpacity: grid.subOpacity,
          subThickness: grid.subThickness,
          strokeModeIsImageSpace: grid.strokeMode == GridStrokeMode.imageSpace,
          showDiagonals: grid.showDiagonals,
          referenceViewportSize: referenceViewportSize,
        ),
        onProgress: onProgress,
        onFallback: onFallback,
      );
      onCancelHandle(cancelFn);
    } catch (e) {
      if (!isCancelled()) {
        onFallback(e.toString());
      }
    }
  }

  static Future<void> _exportWorkerWithCallback(
    _ExportIsolatePayload payload,
    void Function(ExportProgress progress) emitProgress, {
    bool Function()? isCancelled,
    bool yieldToEventLoop = false,
  }) async {
    Future<void> yieldFrame() async {
      if (yieldToEventLoop) {
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
    }

    try {
      final state = EditState.fromJson(payload.editStateJson);
      final format = ExportFormat.values[payload.formatIndex];
      final sourcePath = state.sourcePath;
      if (sourcePath == null) {
        emitProgress(
          const ExportProgress(
            stage: ExportStage.failed,
            errorMessage: 'No source image',
          ),
        );
        return;
      }

      // 1. Decode original source file from disk or in-memory web store.
      emitProgress(
        ExportProgress(
          stage: ExportStage.decoding,
          fraction: 0.08,
          message: sourcePath,
        ),
      );
      await yieldFrame();
      if (isCancelled?.call() ?? false) return;

      final sourceBytes = await PlatformFileIo.readAllBytes(sourcePath);

      var working = img.decodeImage(sourceBytes);
      if (working == null) {
        emitProgress(
          const ExportProgress(
            stage: ExportStage.failed,
            errorMessage: 'Failed to decode original image file.',
          ),
        );
        return;
      }
      if (isCancelled?.call() ?? false) return;

      // Detect transparency once and avoid redundant 3ch->4ch->3ch full-image
      // buffer copies on opaque photos.
      final sourceHasAlpha = _hasMeaningfulAlpha(working);
      final normalizedAngle =
          CoordinateMath.normalizeDegrees(state.rotationDegrees);
      final hasRotationFill = normalizedAngle > 0.01 &&
          normalizedAngle < 359.99 &&
          (normalizedAngle % 90.0 > 0.01 && normalizedAngle % 90.0 < 89.99);
      final keepAlpha = sourceHasAlpha &&
          !(format == ExportFormat.jpeg || format == ExportFormat.bmp) &&
          !hasRotationFill;

      if (keepAlpha && working.numChannels != 4) {
        working = working.convert(numChannels: 4);
      } else if (!keepAlpha && working.numChannels != 3) {
        working = working.convert(numChannels: 3);
      }

      // 2. Apply EXIF orientation (idempotent) + user rotation + crop.
      // Note: `package:image`'s JPEG decoder already bakes EXIF orientation
      // into the decoded pixels and clears `exif.imageIfd.orientation`, so
      // calling `applyExifOrientation` manually from header metadata would
      // double-rotate photos. `bakeOrientation` only acts if still unbaked.
      emitProgress(
        const ExportProgress(
          stage: ExportStage.transforming,
          fraction: 0.28,
        ),
      );
      await yieldFrame();
      if (isCancelled?.call() ?? false) return;

      working = img.bakeOrientation(working);
      working.exif.imageIfd.orientation = null;

      if (normalizedAngle > 0.01 && normalizedAngle < 359.99) {
        working = img.copyRotate(
          working,
          angle: normalizedAngle,
          interpolation: img.Interpolation.cubic,
        );
      }

      final cropRect = CoordinateMath.normalizedToPixelRect(
        normalized: state.cropRect.toRect(),
        imageWidth: working.width.toDouble(),
        imageHeight: working.height.toDouble(),
      );
      if (!state.cropRect.isFull) {
        working = img.copyCrop(
          working,
          x: cropRect.left.round().clamp(0, working.width - 1),
          y: cropRect.top.round().clamp(0, working.height - 1),
          width: cropRect.width.round().clamp(1, working.width),
          height: cropRect.height.round().clamp(1, working.height),
        );
      }

      // 3. Resize to target paper preset / custom dimensions.
      final target = state.targetPaperSize.resolvePixelSize(
        croppedWidth: working.width,
        croppedHeight: working.height,
      );
      if (!state.targetPaperSize.isOriginal &&
          (target.width != working.width || target.height != working.height)) {
        emitProgress(
          ExportProgress(
            stage: ExportStage.resizing,
            fraction: 0.48,
            message: '${target.width} × ${target.height} px',
          ),
        );
        await yieldFrame();
        if (isCancelled?.call() ?? false) return;

        working = _applyFitResize(
          source: working,
          targetWidth: target.width,
          targetHeight: target.height,
          fitMode: state.targetPaperSize.fitMode,
        );
      }

      // 4. Optional BT.709 grayscale.
      // When B&W and output is PNG with no color grid lines, convert to
      // 1-channel BEFORE drawing grid/labels so drawing & encoding touch 1/3 bytes.
      final gridDrawn = payload.includeGrid && state.gridConfig.enabled;
      final isGrayscaleOutput = state.isBlackAndWhite &&
          (!gridDrawn || _isMonochromeGrid(state.gridConfig));

      if (state.isBlackAndWhite) {
        emitProgress(
          const ExportProgress(
            stage: ExportStage.grayscale,
            fraction: 0.62,
          ),
        );
        await yieldFrame();
        if (isCancelled?.call() ?? false) return;

        ExifHelper.applyBt709GrayscaleInPlace(working);
        if (format == ExportFormat.png && isGrayscaleOutput && !keepAlpha) {
          working = working.convert(numChannels: 1);
        }
      }

      // 5. Rasterize precision vector grid, sub-grid, and coordinate labels
      //    using fast axis-aligned integer span blending.
      if (gridDrawn) {
        emitProgress(
          const ExportProgress(
            stage: ExportStage.drawingGrid,
            fraction: 0.74,
          ),
        );
        await yieldFrame();
        if (isCancelled?.call() ?? false) return;

        _drawGridOnImage(
          canvas: working,
          config: state.gridConfig,
          includeLabels: payload.includeLabels && state.gridConfig.showGridLabels,
          referenceViewportSize: payload.referenceViewportSize,
        );
      }

      // 6. Encode using benchmark-verified speed/size sweet spots (100% lossless
      //    for PNG & WebP Lossless; 2x faster & smaller PNG than Paeth L9).
      emitProgress(
        ExportProgress(
          stage: ExportStage.encoding,
          fraction: 0.86,
          message: format.label,
        ),
      );
      await yieldFrame();
      if (isCancelled?.call() ?? false) return;

      final Uint8List encoded = switch (format) {
        ExportFormat.png => img.encodePng(
            working,
            level: 4,
            filter: img.PngFilter.sub,
          ),
        ExportFormat.webpLossless => img.encodeWebP(
            working,
            lossless: true,
            method: 0,
          ),
        ExportFormat.bmp => img.encodeBmp(working),
        ExportFormat.jpeg => img.encodeJpg(
            working,
            quality: payload.jpegQuality.clamp(50, 100),
          ),
      };
      if (isCancelled?.call() ?? false) return;

      // 7. Save output bytes directly to disk (or browser download on Web).
      emitProgress(
        const ExportProgress(
          stage: ExportStage.saving,
          fraction: 0.95,
        ),
      );
      await yieldFrame();
      await PlatformFileIo.saveBytes(
        path: payload.outputPath,
        bytes: encoded,
        mimeType: _mimeTypeFor(format),
        fileName: payload.outputPath,
      );

      emitProgress(
        ExportProgress(
          stage: ExportStage.completed,
          fraction: 1.0,
          outputPath: payload.outputPath,
          outputBytes: encoded.length,
          outputWidth: working.width,
          outputHeight: working.height,
        ),
      );
    } catch (error) {
      emitProgress(
        ExportProgress(
          stage: ExportStage.failed,
          fraction: 0.0,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  static img.Image _applyFitResize({
    required img.Image source,
    required int targetWidth,
    required int targetHeight,
    required FitMode fitMode,
  }) {
    if (fitMode == FitMode.stretch) {
      return img.copyResize(
        source,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.cubic,
      );
    }

    final srcRatio = source.width / source.height;
    final dstRatio = targetWidth / targetHeight;

    if (fitMode == FitMode.cover) {
      int cropW;
      int cropH;
      if (srcRatio > dstRatio) {
        cropH = source.height;
        cropW = (cropH * dstRatio).round().clamp(1, source.width);
      } else {
        cropW = source.width;
        cropH = (cropW / dstRatio).round().clamp(1, source.height);
      }
      final x = ((source.width - cropW) / 2).round();
      final y = ((source.height - cropH) / 2).round();
      final cropped = img.copyCrop(
        source,
        x: x,
        y: y,
        width: cropW,
        height: cropH,
      );
      return img.copyResize(
        cropped,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.cubic,
      );
    }

    // Contain: center on crisp white paper background.
    final canvas = img.Image(
      width: targetWidth,
      height: targetHeight,
      numChannels: 4,
    );
    img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));
    final contained = CoordinateMath.containRect(
      bounds: Rect.fromLTWH(
        0,
        0,
        targetWidth.toDouble(),
        targetHeight.toDouble(),
      ),
      contentAspectRatio: srcRatio,
    );
    final resized = img.copyResize(
      source,
      width: math.max(1, contained.width.round()),
      height: math.max(1, contained.height.round()),
      interpolation: img.Interpolation.cubic,
    );
    img.compositeImage(
      canvas,
      resized,
      dstX: contained.left.round(),
      dstY: contained.top.round(),
    );
    return canvas;
  }

  static void _drawGridOnImage({
    required img.Image canvas,
    required GridConfig config,
    required bool includeLabels,
    required double referenceViewportSize,
  }) {
    final w = canvas.width;
    final h = canvas.height;
    final aspect = w / h;
    final cols = config.majorCountX.clamp(1, 100);
    final rows = config.divisionMode == GridDivisionMode.squareCells
        ? CoordinateMath.squareRowsForColumns(
            columns: cols,
            aspectRatio: aspect,
          )
        : config.majorCountY.clamp(1, 100);

    final cellW = w / cols;
    final cellH = h / rows;

    // Scale stroke widths proportionally to output image dimensions.
    final scaleFactor = config.strokeMode == GridStrokeMode.imageSpace
        ? math.max(1.0, math.max(w, h) / 1200.0)
        : math.max(1.0, math.min(w, h) / math.max(200.0, referenceViewportSize));

    final majorThickness = math.max(1.0, config.majorThickness * scaleFactor);
    final subThickness = math.max(0.75, config.subThickness * scaleFactor);

    final majorColor = _rgbaFromArgb(config.majorColorValue, config.majorOpacity);
    final subColor = _rgbaFromArgb(config.subColorValue, config.subOpacity);

    // 1. Sub-grid lines drawn beneath major grid.
    if (config.subGridEnabled) {
      final divs = config.subGridDivisions == 10 ? 10 : 5;
      final totalSubX = cols * divs;
      final totalSubY = rows * divs;
      for (var i = 1; i < totalSubX; i++) {
        if (i % divs == 0) continue;
        final x = (i * w / totalSubX).round();
        _drawAlphaLine(
          canvas,
          x,
          0,
          x,
          h - 1,
          subColor,
          subThickness,
        );
      }
      for (var j = 1; j < totalSubY; j++) {
        if (j % divs == 0) continue;
        final y = (j * h / totalSubY).round();
        _drawAlphaLine(
          canvas,
          0,
          y,
          w - 1,
          y,
          subColor,
          subThickness,
        );
      }
    }

    // 2. Optional diagonals per major cell.
    if (config.showDiagonals) {
      for (var c = 0; c < cols; c++) {
        for (var r = 0; r < rows; r++) {
          final x0 = (c * cellW).round();
          final y0 = (r * cellH).round();
          final x1 = ((c + 1) * cellW).round().clamp(0, w - 1);
          final y1 = ((r + 1) * cellH).round().clamp(0, h - 1);
          _drawAlphaLine(canvas, x0, y0, x1, y1, subColor, subThickness);
          _drawAlphaLine(canvas, x1, y0, x0, y1, subColor, subThickness);
        }
      }
    }

    // 3. Major grid lines + outer border.
    for (var i = 0; i <= cols; i++) {
      final x = (i * w / cols).round().clamp(0, w - 1);
      _drawAlphaLine(canvas, x, 0, x, h - 1, majorColor, majorThickness);
    }
    for (var j = 0; j <= rows; j++) {
      final y = (j * h / rows).round().clamp(0, h - 1);
      _drawAlphaLine(canvas, 0, y, w - 1, y, majorColor, majorThickness);
    }

    // 4. Optional coordinate labels (1, 2, 3... and A, B, C...).
    if (includeLabels) {
      final font = math.min(w, h) >= 2400
          ? img.arial48
          : math.min(w, h) >= 1200
              ? img.arial24
              : img.arial14;
      final pad = math.max(4, (math.min(cellW, cellH) * 0.06).round());
      final pillColor = img.ColorRgba8(0, 0, 0, 155);
      final textColor = img.ColorRgba8(255, 255, 255, 255);

      for (var c = 0; c < cols; c++) {
        final label = '${c + 1}';
        final lx = (c * cellW + pad).round().clamp(0, w - 1);
        final ly = pad.clamp(0, h - 1);
        final boxW = label.length * (font.lineHeight * 0.65).round() + 10;
        final boxH = font.lineHeight + 4;
        _blendRect(canvas, lx, ly, lx + boxW, ly + boxH, pillColor);
        img.drawString(
          canvas,
          label,
          font: font,
          x: lx + 5,
          y: ly + 2,
          color: textColor,
        );
      }
      for (var r = 0; r < rows; r++) {
        final label = CoordinateMath.rowIndexToLabel(r);
        final lx = pad.clamp(0, w - 1);
        final ly = (r * cellH + pad).round().clamp(0, h - 1);
        final boxW = label.length * (font.lineHeight * 0.65).round() + 10;
        final boxH = font.lineHeight + 4;
        if (r == 0) {
          // Offset slightly below column "1" label so they don't overlap.
          final ny = (ly + boxH + 4).clamp(0, h - 1);
          _blendRect(canvas, lx, ny, lx + boxW, ny + boxH, pillColor);
          img.drawString(
            canvas,
            label,
            font: font,
            x: lx + 5,
            y: ny + 2,
            color: textColor,
          );
        } else {
          _blendRect(canvas, lx, ly, lx + boxW, ly + boxH, pillColor);
          img.drawString(
            canvas,
            label,
            font: font,
            x: lx + 5,
            y: ly + 2,
            color: textColor,
          );
        }
      }
    }
  }

  static img.ColorRgba8 _rgbaFromArgb(int argb, double opacity) {
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    final a = (opacity.clamp(0.0, 1.0) * 255.0).round().clamp(0, 255);
    return img.ColorRgba8(r, g, b, a);
  }

  static void _drawAlphaLine(
    img.Image canvas,
    int x0,
    int y0,
    int x1,
    int y1,
    img.ColorRgba8 color,
    double thickness,
  ) {
    final data = canvas.data;
    if (data is img.ImageDataUint8 && (x0 == x1 || y0 == y1)) {
      final bytes = data.data;
      final ch = canvas.numChannels;
      final w = canvas.width;
      final h = canvas.height;
      final rowStride = w * ch;
      final srcA = color.a.toInt();
      if (srcA <= 0) return;
      final invA = 255 - srcA;
      final sr = color.r.toInt();
      final sg = color.g.toInt();
      final sb = color.b.toInt();
      final half = math.max(0, ((thickness - 1.0) * 0.5).round());

      void blendPixel(int offset) {
        if (ch == 1) {
          final sl = (54 * sr + 183 * sg + 19 * sb) >> 8;
          bytes[offset] = (sl * srcA + bytes[offset] * invA) ~/ 255;
        } else {
          bytes[offset] = (sr * srcA + bytes[offset] * invA) ~/ 255;
          bytes[offset + 1] = (sg * srcA + bytes[offset + 1] * invA) ~/ 255;
          bytes[offset + 2] = (sb * srcA + bytes[offset + 2] * invA) ~/ 255;
        }
      }

      if (x0 == x1) {
        final minX = (x0 - half).clamp(0, w - 1);
        final maxX = (x0 + half).clamp(0, w - 1);
        final minY = math.min(y0, y1).clamp(0, h - 1);
        final maxY = math.max(y0, y1).clamp(0, h - 1);
        for (var y = minY; y <= maxY; y++) {
          final rowOffset = y * rowStride;
          for (var x = minX; x <= maxX; x++) {
            blendPixel(rowOffset + x * ch);
          }
        }
        return;
      }

      final minY = (y0 - half).clamp(0, h - 1);
      final maxY = (y0 + half).clamp(0, h - 1);
      final minX = math.min(x0, x1).clamp(0, w - 1);
      final maxX = math.max(x0, x1).clamp(0, w - 1);
      for (var y = minY; y <= maxY; y++) {
        var offset = y * rowStride + minX * ch;
        for (var x = minX; x <= maxX; x++) {
          blendPixel(offset);
          offset += ch;
        }
      }
      return;
    }

    img.drawLine(
      canvas,
      x1: x0,
      y1: y0,
      x2: x1,
      y2: y1,
      color: color,
      antialias: true,
      thickness: thickness,
    );
  }

  static bool _hasMeaningfulAlpha(img.Image image) {
    if (image.numChannels < 4) return false;
    final step = math.max(1, (image.width * image.height) ~/ 65536);
    var idx = 0;
    for (final pixel in image) {
      if (idx++ % step == 0 && pixel.a < 255) return true;
    }
    return false;
  }

  static bool _isMonochromeColor(int argb) {
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    return r == g && g == b;
  }

  static bool _isMonochromeGrid(GridConfig config) {
    if (!_isMonochromeColor(config.majorColorValue)) return false;
    if ((config.subGridEnabled || config.showDiagonals) &&
        !_isMonochromeColor(config.subColorValue)) {
      return false;
    }
    return true;
  }

  static void _blendRect(
    img.Image canvas,
    int x0,
    int y0,
    int x1,
    int y1,
    img.ColorRgba8 color,
  ) {
    final left = x0.clamp(0, canvas.width - 1);
    final top = y0.clamp(0, canvas.height - 1);
    final right = x1.clamp(0, canvas.width - 1);
    final bottom = y1.clamp(0, canvas.height - 1);
    if (right <= left || bottom <= top) return;
    img.fillRect(
      canvas,
      x1: left,
      y1: top,
      x2: right,
      y2: bottom,
      color: color,
      alphaBlend: true,
    );
  }
}
