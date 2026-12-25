import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Generates a lightweight cached PNG thumbnail directly from an already
/// decoded [ui.Image] preview texture without re-reading the original file.
abstract final class ThumbnailHelper {
  static const int maxThumbnailDimension = 320;

  static Future<Uint8List?> createPngThumbnail(ui.Image source) async {
    final srcW = source.width.toDouble();
    final srcH = source.height.toDouble();
    if (srcW <= 0 || srcH <= 0) return null;

    final longest = math.max(srcW, srcH);
    final scale =
        longest > maxThumbnailDimension ? maxThumbnailDimension / longest : 1.0;
    final dstW = math.max(1, (srcW * scale).round());
    final dstH = math.max(1, (srcH * scale).round());

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.medium;

    canvas.drawImageRect(
      source,
      ui.Rect.fromLTWH(0, 0, srcW, srcH),
      ui.Rect.fromLTWH(0, 0, dstW.toDouble(), dstH.toDouble()),
      paint,
    );

    final picture = recorder.endRecording();
    ui.Image? thumbImage;
    try {
      thumbImage = await picture.toImage(dstW, dstH);
      final byteData =
          await thumbImage.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      thumbImage?.dispose();
      picture.dispose();
    }
  }
}
