import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/core/image_engine/image_export_service.dart';
import 'package:gryd/core/image_engine/image_header_reader.dart';
import 'package:gryd/features/export/domain/export_config.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  test('export does not double-rotate EXIF-oriented JPEG', () async {
    final tempDir = await Directory.systemTemp.createTemp('grid_gen_exif_');
    addTearDown(() => tempDir.delete(recursive: true));

    // Raw 120x80 landscape pixels tagged with EXIF Orientation 6 (90° CW -> 80x120 portrait).
    final src = img.Image(width: 120, height: 80);
    img.fill(src, color: img.ColorRgba8(10, 120, 220, 255));
    src.exif.imageIfd.orientation = 6;

    final srcPath = p.join(tempDir.path, 'oriented.jpg');
    final outPath = p.join(tempDir.path, 'exported.png');
    await File(srcPath).writeAsBytes(img.encodeJpg(src, quality: 95));

    final meta = await ImageHeaderReader.readFromFile(srcPath);
    expect(meta.width, 120);
    expect(meta.height, 80);
    expect(meta.exifOrientation, 6);
    expect(meta.orientedWidth, 80);
    expect(meta.orientedHeight, 120);

    final editState = EditState(
      sourcePath: srcPath,
      sourceMetadata: meta,
      rotationDegrees: 0.0,
      gridConfig: const GridConfig(enabled: false),
    );

    final handle = ImageExportService.startExport(
      editState: editState,
      config: const ExportConfig(format: ExportFormat.png, includeGrid: false),
      outputPath: outPath,
    );

    ExportProgress? last;
    await for (final progress in handle.progressStream) {
      last = progress;
    }

    expect(last?.stage, ExportStage.completed);
    final exportedBytes = await File(outPath).readAsBytes();
    final exported = img.decodePng(exportedBytes)!;
    // Must be 80x120 (oriented once), NOT 120x80 (double-rotated).
    expect(exported.width, 80);
    expect(exported.height, 120);
    // Optimized opaque output should be 3-channel RGB (no wasted alpha channel).
    expect(exported.numChannels, 3);
  });
}
