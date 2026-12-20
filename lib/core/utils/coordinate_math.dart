import 'dart:math' as math;
import 'dart:ui';

/// Pure coordinate and geometry helpers shared between the viewport painter,
/// interactive crop overlay, and background lossless exporter.
abstract final class CoordinateMath {
  /// Returns the axis-aligned bounding box dimensions of a rectangle
  /// (`width` x `height`) rotated by [rotationDegrees].
  static Size rotatedBoundingSize(Size size, double rotationDegrees) {
    final radians = rotationDegrees * (math.pi / 180.0);
    final cosA = math.cos(radians).abs();
    final sinA = math.sin(radians).abs();
    return Size(
      size.width * cosA + size.height * sinA,
      size.width * sinA + size.height * cosA,
    );
  }

  /// Normalizes an angle in degrees to `[0, 360)`.
  static double normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  /// Splits total rotation into nearest 90° quarter-turns and fine angle `[-45, 45]`.
  static ({int quarterTurns, double fineDegrees}) decomposeRotation(
    double totalDegrees,
  ) {
    final normalized = normalizeDegrees(totalDegrees);
    final nearestQuarter = ((normalized + 45.0) / 90.0).floor() % 4;
    var fine = normalized - (nearestQuarter * 90.0);
    if (fine > 180.0) fine -= 360.0;
    if (fine < -180.0) fine += 360.0;
    return (quarterTurns: nearestQuarter, fineDegrees: fine);
  }

  /// Computes a [Rect] that fits [contentAspectRatio] inside [bounds]
  /// preserving aspect ratio (Contain).
  static Rect containRect({
    required Rect bounds,
    required double contentAspectRatio,
  }) {
    if (bounds.isEmpty || contentAspectRatio <= 0) return bounds;
    final boundsRatio = bounds.width / bounds.height;
    double w;
    double h;
    if (contentAspectRatio > boundsRatio) {
      w = bounds.width;
      h = w / contentAspectRatio;
    } else {
      h = bounds.height;
      w = h * contentAspectRatio;
    }
    return Rect.fromCenter(center: bounds.center, width: w, height: h);
  }

  /// Computes the source crop rectangle in pixel coordinates from normalized
  /// bounds `[0..1]` clamped safely within `[0, imageWidth] x [0, imageHeight]`.
  static Rect normalizedToPixelRect({
    required Rect normalized,
    required double imageWidth,
    required double imageHeight,
  }) {
    final left = (normalized.left.clamp(0.0, 1.0)) * imageWidth;
    final top = (normalized.top.clamp(0.0, 1.0)) * imageHeight;
    final right = (normalized.right.clamp(0.0, 1.0)) * imageWidth;
    final bottom = (normalized.bottom.clamp(0.0, 1.0)) * imageHeight;
    return Rect.fromLTRB(
      left,
      top,
      math.max(left + 1.0, right),
      math.max(top + 1.0, bottom),
    );
  }

  /// Computes row label in spreadsheet notation: 0 -> "A", 25 -> "Z", 26 -> "AA".
  static String rowIndexToLabel(int index) {
    if (index < 0) return '';
    var n = index;
    final buffer = StringBuffer();
    while (n >= 0) {
      buffer.writeCharCode(65 + (n % 26));
      n = (n ~/ 26) - 1;
    }
    return buffer.toString().split('').reversed.join();
  }

  /// Computes how many rows match square cells given [majorCountX] columns
  /// and a target frame aspect ratio (`width / height`).
  static int squareRowsForColumns({
    required int columns,
    required double aspectRatio,
  }) {
    if (columns <= 0 || aspectRatio <= 0) return 1;
    return math.max(1, (columns / aspectRatio).round());
  }

  /// Calculates estimated uncompressed RGBA8888 memory footprint in megabytes.
  static double estimateRgbaMemoryMb(int width, int height) {
    return (width * height * 4.0) / (1024.0 * 1024.0);
  }

  /// Calculates megapixels for a pixel size.
  static double megapixels(int width, int height) {
    return (width * height) / 1000000.0;
  }

  /// Formats a byte count into a human-readable string (e.g., "12.4 MB").
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
