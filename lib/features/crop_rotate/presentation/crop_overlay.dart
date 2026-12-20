import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';
import 'package:material_ui/material_ui.dart';

enum _CropHandle {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  left,
  right,
  top,
  bottom,
  move,
  create,
}

/// Interactive non-destructive crop overlay rendered with outer padding so
/// corner and edge handles remain 100% grabbable even at the image borders.
///
/// Supports:
/// - 4 corner handles + 4 edge midpoint pill handles
/// - Dragging anywhere along an edge border
/// - Dragging inside a partial crop frame to reposition it
/// - Dragging anywhere on a full image to draw a brand-new crop box
/// - Optional paper preset aspect-ratio lock
/// - Live pixel dimension badge and desktop hover resize cursors
class CropOverlay extends StatefulWidget {
  const CropOverlay({
    super.key,
    required this.cropRect,
    required this.imageSize,
    required this.sourcePixelSize,
    required this.lockedAspectRatio,
    required this.onChanged,
    required this.onChangeEnd,
  });

  /// Outer hit-test margin surrounding the image frame so corner handles at
  /// `(0, 0)`..`(w, h)` are never clipped or hard to grab.
  static const double handlePad = 24.0;

  final NormalizedRect cropRect;
  final Size imageSize;
  final Size sourcePixelSize;
  final double? lockedAspectRatio;
  final ValueChanged<NormalizedRect> onChanged;
  final ValueChanged<NormalizedRect> onChangeEnd;

  @override
  State<CropOverlay> createState() => _CropOverlayState();
}

class _CropOverlayState extends State<CropOverlay> {
  static const double _minFraction = 0.05;
  static const double _cornerHitRadius = 26.0;
  static const double _edgeHitThickness = 18.0;

  _CropHandle? _activeHandle;
  _CropHandle? _hoverHandle;
  Offset? _dragStartLocal;
  NormalizedRect? _startCrop;

  Rect _cropPixelRect() {
    const pad = CropOverlay.handlePad;
    return Rect.fromLTRB(
      pad + widget.cropRect.left * widget.imageSize.width,
      pad + widget.cropRect.top * widget.imageSize.height,
      pad + widget.cropRect.right * widget.imageSize.width,
      pad + widget.cropRect.bottom * widget.imageSize.height,
    );
  }

  _CropHandle _hitTest(Offset localPos, Rect crop) {
    // 1. Corners take highest priority.
    if ((localPos - crop.topLeft).distance <= _cornerHitRadius) {
      return _CropHandle.topLeft;
    }
    if ((localPos - crop.topRight).distance <= _cornerHitRadius) {
      return _CropHandle.topRight;
    }
    if ((localPos - crop.bottomLeft).distance <= _cornerHitRadius) {
      return _CropHandle.bottomLeft;
    }
    if ((localPos - crop.bottomRight).distance <= _cornerHitRadius) {
      return _CropHandle.bottomRight;
    }

    // 2. Full-length edge strips.
    final inVerticalSpan =
        localPos.dy >= crop.top - _edgeHitThickness &&
        localPos.dy <= crop.bottom + _edgeHitThickness;
    final inHorizontalSpan =
        localPos.dx >= crop.left - _edgeHitThickness &&
        localPos.dx <= crop.right + _edgeHitThickness;

    if (inVerticalSpan && (localPos.dx - crop.left).abs() <= _edgeHitThickness) {
      return _CropHandle.left;
    }
    if (inVerticalSpan && (localPos.dx - crop.right).abs() <= _edgeHitThickness) {
      return _CropHandle.right;
    }
    if (inHorizontalSpan && (localPos.dy - crop.top).abs() <= _edgeHitThickness) {
      return _CropHandle.top;
    }
    if (inHorizontalSpan && (localPos.dy - crop.bottom).abs() <= _edgeHitThickness) {
      return _CropHandle.bottom;
    }

    // 3. Inside the crop frame: move if cropped, otherwise draw a new crop box.
    if (crop.contains(localPos)) {
      return widget.cropRect.isFull ? _CropHandle.create : _CropHandle.move;
    }

    return _CropHandle.create;
  }

  MouseCursor _cursorForHandle(_CropHandle? handle) {
    return switch (handle) {
      _CropHandle.topLeft || _CropHandle.bottomRight =>
        SystemMouseCursors.resizeUpLeftDownRight,
      _CropHandle.topRight || _CropHandle.bottomLeft =>
        SystemMouseCursors.resizeUpRightDownLeft,
      _CropHandle.left || _CropHandle.right =>
        SystemMouseCursors.resizeLeftRight,
      _CropHandle.top || _CropHandle.bottom =>
        SystemMouseCursors.resizeUpDown,
      _CropHandle.move => SystemMouseCursors.move,
      _CropHandle.create || null => SystemMouseCursors.precise,
    };
  }

  void _onHover(PointerHoverEvent event) {
    final handle = _hitTest(event.localPosition, _cropPixelRect());
    if (handle != _hoverHandle) {
      setState(() => _hoverHandle = handle);
    }
  }

  void _onPanStart(DragStartDetails details) {
    final crop = _cropPixelRect();
    final handle = _hitTest(details.localPosition, crop);
    setState(() {
      _activeHandle = handle;
      _dragStartLocal = details.localPosition;
      _startCrop = widget.cropRect;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final handle = _activeHandle;
    final start = _dragStartLocal;
    final base = _startCrop;
    if (handle == null || start == null || base == null) return;
    if (widget.imageSize.isEmpty) return;

    const pad = CropOverlay.handlePad;
    final wImg = widget.imageSize.width;
    final hImg = widget.imageSize.height;

    double l = base.left;
    double t = base.top;
    double r = base.right;
    double b = base.bottom;

    if (handle == _CropHandle.create) {
      final sx = ((start.dx - pad) / wImg).clamp(0.0, 1.0);
      final sy = ((start.dy - pad) / hImg).clamp(0.0, 1.0);
      final cx = ((details.localPosition.dx - pad) / wImg).clamp(0.0, 1.0);
      final cy = ((details.localPosition.dy - pad) / hImg).clamp(0.0, 1.0);

      if ((cx - sx).abs() < 0.01 && (cy - sy).abs() < 0.01) return;

      l = math.min(sx, cx);
      r = math.max(sx, cx);
      t = math.min(sy, cy);
      b = math.max(sy, cy);

      if (r - l < _minFraction) r = (l + _minFraction).clamp(0.0, 1.0);
      if (b - t < _minFraction) b = (t + _minFraction).clamp(0.0, 1.0);
      if (r - l < _minFraction) l = (r - _minFraction).clamp(0.0, 1.0);
      if (b - t < _minFraction) t = (b - _minFraction).clamp(0.0, 1.0);

      widget.onChanged(
        _applyAspectLock(
          l: l,
          t: t,
          r: r,
          b: b,
          anchorRight: cx < sx,
          anchorBottom: cy < sy,
        ),
      );
      return;
    }

    final dx = (details.localPosition.dx - start.dx) / wImg;
    final dy = (details.localPosition.dy - start.dy) / hImg;

    switch (handle) {
      case _CropHandle.move:
        final w = base.width;
        final h = base.height;
        l = (base.left + dx).clamp(0.0, 1.0 - w);
        t = (base.top + dy).clamp(0.0, 1.0 - h);
        r = l + w;
        b = t + h;
        widget.onChanged(NormalizedRect(left: l, top: t, right: r, bottom: b));
        return;
      case _CropHandle.topLeft:
        l = (base.left + dx).clamp(0.0, base.right - _minFraction);
        t = (base.top + dy).clamp(0.0, base.bottom - _minFraction);
      case _CropHandle.topRight:
        r = (base.right + dx).clamp(base.left + _minFraction, 1.0);
        t = (base.top + dy).clamp(0.0, base.bottom - _minFraction);
      case _CropHandle.bottomLeft:
        l = (base.left + dx).clamp(0.0, base.right - _minFraction);
        b = (base.bottom + dy).clamp(base.top + _minFraction, 1.0);
      case _CropHandle.bottomRight:
        r = (base.right + dx).clamp(base.left + _minFraction, 1.0);
        b = (base.bottom + dy).clamp(base.top + _minFraction, 1.0);
      case _CropHandle.left:
        l = (base.left + dx).clamp(0.0, base.right - _minFraction);
      case _CropHandle.right:
        r = (base.right + dx).clamp(base.left + _minFraction, 1.0);
      case _CropHandle.top:
        t = (base.top + dy).clamp(0.0, base.bottom - _minFraction);
      case _CropHandle.bottom:
        b = (base.bottom + dy).clamp(base.top + _minFraction, 1.0);
      case _CropHandle.create:
        break;
    }

    final anchorRight = handle == _CropHandle.topLeft ||
        handle == _CropHandle.bottomLeft ||
        handle == _CropHandle.left;
    final anchorBottom = handle == _CropHandle.topLeft ||
        handle == _CropHandle.topRight ||
        handle == _CropHandle.top;

    final next = _applyAspectLock(
      l: l,
      t: t,
      r: r,
      b: b,
      anchorRight: anchorRight,
      anchorBottom: anchorBottom,
      heightDriven: handle == _CropHandle.top || handle == _CropHandle.bottom,
    );
    widget.onChanged(next);
  }

  NormalizedRect _applyAspectLock({
    required double l,
    required double t,
    required double r,
    required double b,
    required bool anchorRight,
    required bool anchorBottom,
    bool heightDriven = false,
  }) {
    final locked = widget.lockedAspectRatio;
    if (locked == null || locked <= 0 || widget.imageSize.isEmpty) {
      return NormalizedRect(
        left: l.clamp(0.0, 1.0),
        top: t.clamp(0.0, 1.0),
        right: r.clamp(0.0, 1.0),
        bottom: b.clamp(0.0, 1.0),
      );
    }

    final imageAspect = widget.imageSize.width / widget.imageSize.height;
    final normRatio = locked / imageAspect; // (r - l) / (b - t)

    double w = r - l;
    double h = b - t;

    if (heightDriven) {
      w = h * normRatio;
    } else {
      h = w / normRatio;
    }

    final maxW = anchorRight ? r : (1.0 - l);
    final maxH = anchorBottom ? b : (1.0 - t);

    if (w > maxW) {
      w = maxW;
      h = w / normRatio;
    }
    if (h > maxH) {
      h = maxH;
      w = h * normRatio;
    }

    if (anchorRight) {
      l = (r - w).clamp(0.0, r - _minFraction);
    } else {
      r = (l + w).clamp(l + _minFraction, 1.0);
    }
    if (anchorBottom) {
      t = (b - h).clamp(0.0, b - _minFraction);
    } else {
      b = (t + h).clamp(t + _minFraction, 1.0);
    }

    return NormalizedRect(left: l, top: t, right: r, bottom: b);
  }

  void _onPanEnd(DragEndDetails _) {
    final endCrop = widget.cropRect;
    setState(() {
      _activeHandle = null;
      _dragStartLocal = null;
      _startCrop = null;
    });
    widget.onChangeEnd(endCrop);
  }

  @override
  Widget build(BuildContext context) {
    final totalSize = Size(
      widget.imageSize.width + CropOverlay.handlePad * 2,
      widget.imageSize.height + CropOverlay.handlePad * 2,
    );
    final cropPxW = (widget.sourcePixelSize.width * widget.cropRect.width)
        .round()
        .clamp(1, 65536);
    final cropPxH = (widget.sourcePixelSize.height * widget.cropRect.height)
        .round()
        .clamp(1, 65536);

    return MouseRegion(
      cursor: _cursorForHandle(_activeHandle ?? _hoverHandle),
      onHover: _onHover,
      onExit: (_) {
        if (_hoverHandle != null) setState(() => _hoverHandle = null);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: CustomPaint(
          size: totalSize,
          painter: _CropOverlayPainter(
            cropRect: widget.cropRect,
            imageSize: widget.imageSize,
            accentColor: Theme.of(context).colorScheme.primary,
            dimensionsLabel: '$cropPxW × $cropPxH px',
            isFull: widget.cropRect.isFull,
          ),
        ),
      ),
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  const _CropOverlayPainter({
    required this.cropRect,
    required this.imageSize,
    required this.accentColor,
    required this.dimensionsLabel,
    required this.isFull,
  });

  final NormalizedRect cropRect;
  final Size imageSize;
  final Color accentColor;
  final String dimensionsLabel;
  final bool isFull;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = CropOverlay.handlePad;
    final imageBounds = Rect.fromLTWH(pad, pad, imageSize.width, imageSize.height);
    final crop = Rect.fromLTRB(
      pad + cropRect.left * imageSize.width,
      pad + cropRect.top * imageSize.height,
      pad + cropRect.right * imageSize.width,
      pad + cropRect.bottom * imageSize.height,
    );

    // Dim area outside the crop frame (only over the image bounds).
    if (!isFull) {
      final dimPath = Path()
        ..addRect(imageBounds)
        ..addRect(crop)
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(dimPath, Paint()..color = const Color(0xAA000000));
    }

    // Rule-of-thirds guides inside crop frame.
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    for (var i = 1; i <= 2; i++) {
      final x = crop.left + crop.width * (i / 3);
      final y = crop.top + crop.height * (i / 3);
      canvas.drawLine(Offset(x, crop.top), Offset(x, crop.bottom), guidePaint);
      canvas.drawLine(Offset(crop.left, y), Offset(crop.right, y), guidePaint);
    }

    // Crisp crop border.
    canvas.drawRect(
      crop,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );

    // Corner L-brackets + subtle dark halo for contrast on bright skies/paper.
    final handleLen = math.min(24.0, math.min(crop.width, crop.height) * 0.25);
    final shadowPaint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;
    final handlePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    void drawCorner(Offset corner, double dx, double dy) {
      canvas.drawLine(corner, corner + Offset(dx * handleLen, 0), shadowPaint);
      canvas.drawLine(corner, corner + Offset(0, dy * handleLen), shadowPaint);
      canvas.drawLine(corner, corner + Offset(dx * handleLen, 0), handlePaint);
      canvas.drawLine(corner, corner + Offset(0, dy * handleLen), handlePaint);
    }

    drawCorner(crop.topLeft, 1, 1);
    drawCorner(crop.topRight, -1, 1);
    drawCorner(crop.bottomLeft, 1, -1);
    drawCorner(crop.bottomRight, -1, -1);

    // Midpoint edge pill handles (top, bottom, left, right).
    final pillFill = Paint()..color = Colors.white;
    final pillStroke = Paint()
      ..color = accentColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final hPillW = math.min(34.0, crop.width * 0.25);
    final vPillH = math.min(34.0, crop.height * 0.25);

    void drawPill(Offset center, double w, double h) {
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w, height: h),
        const Radius.circular(4),
      );
      canvas.drawRRect(rr, pillFill);
      canvas.drawRRect(rr, pillStroke);
    }

    drawPill(Offset(crop.center.dx, crop.top), hPillW, 7);
    drawPill(Offset(crop.center.dx, crop.bottom), hPillW, 7);
    drawPill(Offset(crop.left, crop.center.dy), 7, vPillH);
    drawPill(Offset(crop.right, crop.center.dy), 7, vPillH);

    // Live pixel dimension pill inside bottom-center of crop frame.
    if (crop.width > 90 && crop.height > 40) {
      final tp = TextPainter(
        text: TextSpan(
          text: isFull ? 'Drag edge or inside to crop · $dimensionsLabel' : dimensionsLabel,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(80, crop.width - 16));

      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crop.center.dx, crop.bottom - 20),
          width: tp.width + 16,
          height: tp.height + 8,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(badgeRect, Paint()..color = const Color(0xC814161A));
      tp.paint(canvas, Offset(badgeRect.left + 8, badgeRect.top + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) =>
      oldDelegate.cropRect != cropRect ||
      oldDelegate.imageSize != imageSize ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.dimensionsLabel != dimensionsLabel ||
      oldDelegate.isFull != isFull;
}
