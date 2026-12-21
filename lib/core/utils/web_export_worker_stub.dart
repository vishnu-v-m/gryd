import 'package:gryd/core/utils/web_export_worker.dart';
import 'package:gryd/features/export/domain/export_config.dart';

bool get isWebExportWorkerSupported => false;

void Function() runWebExportWorker({
  required WebExportWorkerJob job,
  required void Function(ExportProgress progress) onProgress,
  required void Function(String reason) onFallback,
}) {
  onFallback('Web export worker is only supported on Web.');
  return () {};
}
