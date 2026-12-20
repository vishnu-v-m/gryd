import 'dart:math' as math;

import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:material_ui/material_ui.dart';

/// Precision GPU vector grid & sub-grid overlay painted directly inside the
/// transformed coordinate frame of the cropped image so zooming and panning
/// never cause drift or misalignment.
class GridPainter extends CustomPainter {
  const GridPainter({
    required this.config,
    required this.majorCountY,
    required this.currentZoom,
  });

  final GridConfig config;
  final int majorCountY;
  final double currentZoom;

  @override
  void paint(Canvas canvas, Size size) {
    if (!config.enabled || size.isEmpty) return;

    final cols = config.majorCountX.clamp(1, 100);
    final rows = majorCountY.clamp(1, 100);
    final zoom = math.max(0.05, currentZoom);

    // Determine stroke widths for Screen-Space (constant visual dp) vs
    // Image-Space (proportional to image canvas dimensions).
    final double majorStrokeWidth;
    final double subStrokeWidth;
    if (config.strokeMode == GridStrokeMode.screenSpace) {
      majorStrokeWidth = config.majorThickness / zoom;
      subStrokeWidth = config.subThickness / zoom;
    } else {
      final imageScale = math.max(0.5, math.max(size.width, size.height) / 600.0);
      majorStrokeWidth = config.majorThickness * imageScale;
      subStrokeWidth = config.subThickness * imageScale;
    }

    final cellW = size.width / cols;
    final cellH = size.height / rows;

    // Auto-fade dense sub-grid lines when zoomed far out so the artwork
    // stays readable instead of turning into a solid block of color.
    double subOpacity = config.subOpacity.clamp(0.0, 1.0);
    if (config.subGridEnabled && config.autoFadeSubGrid) {
      final divs = config.subGridDivisions == 10 ? 10 : 5;
      final onScreenSubCellPx = math.min(cellW, cellH) * zoom / divs;
      if (onScreenSubCellPx < 4.0) {
        subOpacity = 0.0;
      } else if (onScreenSubCellPx < 10.0) {
        subOpacity *= (onScreenSubCellPx - 4.0) / 6.0;
      }
    }

    // 1. Sub-grid lines (5x5 or 10x10 equal subdivisions per major cell).
    if (config.subGridEnabled && subOpacity > 0.01) {
      final divs = config.subGridDivisions == 10 ? 10 : 5;
      final subPaint = Paint()
        ..color = Color(config.subColorValue).withValues(alpha: subOpacity)
        ..strokeWidth = subStrokeWidth
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;

      final totalSubX = cols * divs;
      final totalSubY = rows * divs;
      final subPath = Path();

      for (var i = 1; i < totalSubX; i++) {
        if (i % divs == 0) continue;
        final x = i * size.width / totalSubX;
        subPath.moveTo(x, 0);
        subPath.lineTo(x, size.height);
      }
      for (var j = 1; j < totalSubY; j++) {
        if (j % divs == 0) continue;
        final y = j * size.height / totalSubY;
        subPath.moveTo(0, y);
        subPath.lineTo(size.width, y);
      }
      canvas.drawPath(subPath, subPaint);
    }

    // 2. Optional cell diagonals (helps artists verify angles & symmetry).
    if (config.showDiagonals) {
      final diagPaint = Paint()
        ..color = Color(config.subColorValue)
            .withValues(alpha: (config.subOpacity * 0.85).clamp(0.05, 1.0))
        ..strokeWidth = subStrokeWidth
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;

      final diagPath = Path();
      for (var c = 0; c < cols; c++) {
        for (var r = 0; r < rows; r++) {
          final x0 = c * cellW;
          final y0 = r * cellH;
          final x1 = (c + 1) * cellW;
          final y1 = (r + 1) * cellH;
          diagPath.moveTo(x0, y0);
          diagPath.lineTo(x1, y1);
          diagPath.moveTo(x1, y0);
          diagPath.lineTo(x0, y1);
        }
      }
      canvas.drawPath(diagPath, diagPaint);
    }

    // 3. Major grid lines + outer border frame.
    final majorPaint = Paint()
      ..color = Color(config.majorColorValue)
          .withValues(alpha: config.majorOpacity.clamp(0.0, 1.0))
      ..strokeWidth = majorStrokeWidth
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final majorPath = Path();
    for (var i = 0; i <= cols; i++) {
      final x = i * size.width / cols;
      majorPath.moveTo(x, 0);
      majorPath.lineTo(x, size.height);
    }
    for (var j = 0; j <= rows; j++) {
      final y = j * size.height / rows;
      majorPath.moveTo(0, y);
      majorPath.lineTo(size.width, y);
    }
    canvas.drawPath(majorPath, majorPaint);

    // 4. Optional edge coordinate labels (1, 2, 3… horizontally; A, B, C… vertically).
    if (config.showGridLabels) {
      _paintLabels(canvas, size, cols, rows, cellW, cellH, zoom);
    }
  }

  void _paintLabels(
    Canvas canvas,
    Size size,
    int cols,
    int rows,
    double cellW,
    double cellH,
    double zoom,
  ) {
    final minCellOnScreen = math.min(cellW, cellH) * zoom;
    if (minCellOnScreen < 20.0) return;

    final fontSize = (11.0 / zoom).clamp(4.0, math.min(cellW, cellH) * 0.35);
    final padX = 4.0 / zoom;
    final padY = 2.0 / zoom;
    final offset = 4.0 / zoom;
    final radius = Radius.circular(3.0 / zoom);

    final bgPaint = Paint()
      ..color = const Color(0xAA000000)
      ..style = PaintingStyle.fill;

    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.1,
    );

    final painter = TextPainter(textDirection: TextDirection.ltr);

    double col1Bottom = offset;
    for (var c = 0; c < cols; c++) {
      painter.text = TextSpan(text: '${c + 1}', style: textStyle);
      painter.layout();
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          c * cellW + offset,
          offset,
          painter.width + padX * 2,
          painter.height + padY * 2,
        ),
        radius,
      );
      canvas.drawRRect(rect, bgPaint);
      painter.paint(canvas, Offset(rect.left + padX, rect.top + padY));
      if (c == 0) col1Bottom = rect.bottom + offset * 0.6;
    }

    for (var r = 0; r < rows; r++) {
      final label = CoordinateMath.rowIndexToLabel(r);
      painter.text = TextSpan(text: label, style: textStyle);
      painter.layout();
      final top = r == 0 ? col1Bottom : r * cellH + offset;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          offset,
          top,
          painter.width + padX * 2,
          painter.height + padY * 2,
        ),
        radius,
      );
      canvas.drawRRect(rect, bgPaint);
      painter.paint(canvas, Offset(rect.left + padX, rect.top + padY));
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.config != config ||
        oldDelegate.majorCountY != majorCountY ||
        (oldDelegate.currentZoom - currentZoom).abs() > 0.01;
  }
}
