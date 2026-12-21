import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:gryd/core/utils/web_export_worker.dart';
import 'package:gryd/features/export/domain/export_config.dart';
import 'package:web/web.dart' as web;

bool get isWebExportWorkerSupported => true;

extension type _WorkerMessage(JSObject _) implements JSObject {
  external JSString? get type;
  external JSNumber? get stage;
  external JSNumber? get fraction;
  external JSString? get message;
  external JSString? get reason;
  external JSArrayBuffer? get bytes;
  external JSNumber? get width;
  external JSNumber? get height;
  external JSNumber? get byteLength;
  external JSString? get mimeType;
}

void Function() runWebExportWorker({
  required WebExportWorkerJob job,
  required void Function(ExportProgress progress) onProgress,
  required void Function(String reason) onFallback,
}) {
  var terminated = false;
  web.Worker? worker;

  void disposeWorker() {
    if (terminated) return;
    terminated = true;
    worker?.terminate();
    worker = null;
  }

  try {
    worker = web.Worker('export_worker.js'.toJS);
  } catch (e) {
    disposeWorker();
    onFallback('Could not start export worker: $e');
    return () {};
  }

  worker!.onmessage = ((web.MessageEvent event) {
    if (terminated) return;
    final rawData = event.data;
    if (rawData == null || !rawData.isA<JSObject>()) {
      disposeWorker();
      onFallback('Invalid worker response');
      return;
    }

    final data = _WorkerMessage(rawData as JSObject);
    final type = data.type?.toDart;

    if (type == 'progress') {
      final stageIndex = data.stage?.toDartInt ?? ExportStage.decoding.index;
      final safeStage = stageIndex >= 0 && stageIndex < ExportStage.values.length
          ? ExportStage.values[stageIndex]
          : ExportStage.decoding;
      final fraction = data.fraction?.toDartDouble ?? 0.0;
      onProgress(
        ExportProgress(
          stage: safeStage,
          fraction: fraction,
          message: data.message?.toDart,
        ),
      );
      return;
    }

    if (type == 'fallback') {
      final reason = data.reason?.toDart ?? 'Browser canvas export unavailable';
      disposeWorker();
      onFallback(reason);
      return;
    }

    if (type == 'completed') {
      final buffer = data.bytes;
      final width = data.width?.toDartInt ?? job.targetWidth;
      final height = data.height?.toDartInt ?? job.targetHeight;
      final byteLength = data.byteLength?.toDartInt ?? 0;
      final mimeType = data.mimeType?.toDart ?? job.outputMimeType;
      disposeWorker();

      if (buffer == null) {
        onFallback('Worker returned empty image buffer');
        return;
      }

      final outBytes = buffer.toDart.asUint8List();
      unawaited(
        PlatformFileIo.saveBytes(
          path: job.outputPath,
          bytes: outBytes,
          mimeType: mimeType,
          fileName: job.outputPath,
        ).then((_) {
          onProgress(
            ExportProgress(
              stage: ExportStage.completed,
              fraction: 1.0,
              outputPath: job.outputPath,
              outputBytes: byteLength > 0 ? byteLength : outBytes.length,
              outputWidth: width,
              outputHeight: height,
            ),
          );
        }).catchError((Object e) {
          onProgress(
            ExportProgress(
              stage: ExportStage.failed,
              fraction: 0.0,
              errorMessage: e.toString(),
            ),
          );
        }),
      );
      return;
    }
  }).toJS;

  worker!.onerror = ((web.ErrorEvent event) {
    if (terminated) return;
    disposeWorker();
    onFallback(event.message);
  }).toJS;

  // Copy bytes before transfer so ImageSourceStore keeps the unmodified source
  // buffer intact for subsequent re-exports.
  final copiedBytes = Uint8List.fromList(job.sourceBytes);
  final jsBytes = copiedBytes.toJS;
  final jsBuffer = jsBytes.getProperty<JSArrayBuffer>('buffer'.toJS);

  final payload = JSObject()
    ..setProperty('sourceBytes'.toJS, jsBuffer)
    ..setProperty('outputPath'.toJS, job.outputPath.toJS)
    ..setProperty('outputMimeType'.toJS, job.outputMimeType.toJS)
    ..setProperty('formatLabel'.toJS, job.formatLabel.toJS)
    ..setProperty('jpegQuality'.toJS, job.jpegQuality.toJS)
    ..setProperty('rotationDegrees'.toJS, job.rotationDegrees.toJS)
    ..setProperty('cropLeft'.toJS, job.cropLeft.toJS)
    ..setProperty('cropTop'.toJS, job.cropTop.toJS)
    ..setProperty('cropRight'.toJS, job.cropRight.toJS)
    ..setProperty('cropBottom'.toJS, job.cropBottom.toJS)
    ..setProperty('isOriginalPaper'.toJS, job.isOriginalPaper.toJS)
    ..setProperty('targetWidth'.toJS, job.targetWidth.toJS)
    ..setProperty('targetHeight'.toJS, job.targetHeight.toJS)
    ..setProperty('fitMode'.toJS, job.fitMode.toJS)
    ..setProperty('isBlackAndWhite'.toJS, job.isBlackAndWhite.toJS)
    ..setProperty('drawGrid'.toJS, job.drawGrid.toJS)
    ..setProperty('includeLabels'.toJS, job.includeLabels.toJS)
    ..setProperty('cols'.toJS, job.cols.toJS)
    ..setProperty('rows'.toJS, job.rows.toJS)
    ..setProperty('majorColorValue'.toJS, job.majorColorValue.toJS)
    ..setProperty('majorOpacity'.toJS, job.majorOpacity.toJS)
    ..setProperty('majorThickness'.toJS, job.majorThickness.toJS)
    ..setProperty('subGridEnabled'.toJS, job.subGridEnabled.toJS)
    ..setProperty('subGridDivisions'.toJS, job.subGridDivisions.toJS)
    ..setProperty('subColorValue'.toJS, job.subColorValue.toJS)
    ..setProperty('subOpacity'.toJS, job.subOpacity.toJS)
    ..setProperty('subThickness'.toJS, job.subThickness.toJS)
    ..setProperty('strokeModeIsImageSpace'.toJS, job.strokeModeIsImageSpace.toJS)
    ..setProperty('showDiagonals'.toJS, job.showDiagonals.toJS)
    ..setProperty('referenceViewportSize'.toJS, job.referenceViewportSize.toJS);

  worker!.postMessage(payload, <JSAny>[jsBuffer].toJS);

  return disposeWorker;
}
