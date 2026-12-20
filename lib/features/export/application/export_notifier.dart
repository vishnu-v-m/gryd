import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/image_engine/image_export_service.dart';
import 'package:gryd/core/utils/file_access_service.dart';
import 'package:gryd/features/export/domain/export_config.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:path/path.dart' as p;

final exportProvider =
    NotifierProvider<ExportNotifier, ExportProgress>(ExportNotifier.new);

class ExportNotifier extends Notifier<ExportProgress> {
  ExportTaskHandle? _activeHandle;
  StreamSubscription<ExportProgress>? _subscription;

  @override
  ExportProgress build() {
    ref.onDispose(_cleanup);
    return const ExportProgress();
  }

  void _cleanup() {
    _subscription?.cancel();
    _subscription = null;
    _activeHandle = null;
  }

  void reset() {
    cancel();
    state = const ExportProgress();
  }

  void cancel() {
    _activeHandle?.cancel();
    _cleanup();
  }

  Future<void> runExport({
    required EditState editState,
    required ExportConfig config,
    double referenceViewportSize = 800.0,
  }) async {
    if (!editState.hasImage) return;

    final baseName = editState.sourceMetadata?.fileName != null
        ? p.basenameWithoutExtension(editState.sourceMetadata!.fileName!)
        : 'sketch_grid';
    final suggestedName = '${baseName}_grid.${config.format.extension}';

    final savePath = await FileAccessService.pickSaveLocation(
      suggestedFileName: suggestedName,
      extension: config.format.extension,
      preferGalleryTemp: config.saveToGallery,
    );
    if (savePath == null) return;

    _cleanup();
    state = const ExportProgress(
      stage: ExportStage.decoding,
      fraction: 0.05,
    );

    final handle = ImageExportService.startExport(
      editState: editState,
      config: config,
      outputPath: savePath,
      referenceViewportSize: referenceViewportSize,
    );
    _activeHandle = handle;

    _subscription = handle.progressStream.listen((progress) async {
      if (progress.stage == ExportStage.completed &&
          config.saveToGallery &&
          progress.outputPath != null) {
        try {
          await FileAccessService.saveToGallery(progress.outputPath!);
          state = progress.copyWith(
            message: 'Saved to Gallery (${progress.outputWidth} × ${progress.outputHeight} px)',
          );
        } catch (e) {
          state = progress.copyWith(
            message: 'Saved file, but could not add to Gallery: $e',
          );
        }
      } else {
        state = progress;
      }
      if (!progress.isRunning) {
        _cleanup();
      }
    });
  }
}
