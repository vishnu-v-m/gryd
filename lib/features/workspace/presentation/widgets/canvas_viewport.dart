import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/theme/app_theme.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/features/crop_rotate/presentation/crop_overlay.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';
import 'package:gryd/features/workspace/presentation/widgets/grid_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Controller hook so parent toolbars and keyboard shortcuts can trigger
/// Fit-to-Screen or inspect the current zoom level.
class CanvasViewportController {
  VoidCallback? _fitCallback;
  double Function()? _viewportSizeGetter;

  void attach({
    required VoidCallback onFit,
    required double Function() getReferenceSize,
  }) {
    _fitCallback = onFit;
    _viewportSizeGetter = getReferenceSize;
  }

  void detach() {
    _fitCallback = null;
    _viewportSizeGetter = null;
  }

  void fitToScreen() => _fitCallback?.call();
  double get referenceViewportSize => _viewportSizeGetter?.call() ?? 800.0;
}

/// High-fidelity GPU reference canvas that renders directly from the full
/// `ui.Image` texture on every frame (zero `saveLayer` blur!).
///
/// Key rendering properties:
/// - **Razor-sharp zooming:** Draws `ui.Image` directly via `canvas.drawImageRect`
///   inside the transformed canvas space with `FilterQuality.high` (when zooming
///   down) / `FilterQuality.medium` (crisp native pixels when magnifying) and
///   zero intermediate `ColorFiltered` / `FittedBox` offscreen raster layers.
/// - **Zero-copy B&W toggle:** Applies the ITU-R BT.709 matrix directly on the
///   `Paint.colorFilter` only when B&W is enabled.
/// - **Exact aligned vector grid:** `GridPainter` draws inside the exact same
///   cropped paper frame transform so zooming/panning never drifts.
/// - **Clean Crop Mode:** Renders `CropOverlay` directly in screen space with
///   outer handle padding so corners & edges are always grabbable.
class CanvasViewport extends StatefulWidget {
  const CanvasViewport({
    super.key,
    required this.previewImage,
    required this.editState,
    required this.isCropMode,
    required this.lockCropAspectRatio,
    required this.isSpacePressed,
    required this.isFullscreen,
    required this.controller,
    required this.onSingleTap,
    required this.onCropChanged,
    required this.onCropChangeEnd,
  });

  final ui.Image previewImage;
  final EditState editState;
  final bool isCropMode;
  final bool lockCropAspectRatio;
  final bool isSpacePressed;
  final bool isFullscreen;
  final CanvasViewportController controller;
  final VoidCallback onSingleTap;
  final ValueChanged<NormalizedRect> onCropChanged;
  final ValueChanged<NormalizedRect> onCropChangeEnd;

  @override
  State<CanvasViewport> createState() => _CanvasViewportState();
}

class _CanvasViewportState extends State<CanvasViewport>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  Offset _pan = Offset.zero;
  double _gestureStartScale = 1.0;
  Offset _gestureStartFocal = Offset.zero;
  Offset _gestureStartPan = Offset.zero;
  bool _didPanOrScale = false;
  Size _lastViewportSize = const Size(800, 600);

  late final AnimationController _fitAnimController;
  double _animFromScale = 1.0;
  Offset _animFromPan = Offset.zero;

  @override
  void initState() {
    super.initState();
    _fitAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..addListener(_onFitAnimTick);
    widget.controller.attach(
      onFit: _fitToScreen,
      getReferenceSize: () =>
          math.min(_lastViewportSize.width, _lastViewportSize.height),
    );
  }

  void _onFitAnimTick() {
    final t = Curves.easeOutCubic.transform(_fitAnimController.value);
    setState(() {
      _scale = ui.lerpDouble(_animFromScale, 1.0, t)!;
      _pan = Offset.lerp(_animFromPan, Offset.zero, t)!;
    });
  }

  @override
  void didUpdateWidget(covariant CanvasViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.detach();
      widget.controller.attach(
        onFit: _fitToScreen,
        getReferenceSize: () =>
            math.min(_lastViewportSize.width, _lastViewportSize.height),
      );
    }
    if (oldWidget.editState.sourcePath != widget.editState.sourcePath ||
        (oldWidget.isCropMode != widget.isCropMode && widget.isCropMode)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitToScreen());
    }
  }

  @override
  void dispose() {
    _fitAnimController.dispose();
    widget.controller.detach();
    super.dispose();
  }

  void _fitToScreen() {
    if (!mounted) return;
    if ((_scale - 1.0).abs() < 0.005 && _pan.distance < 0.5) {
      setState(() {
        _scale = 1.0;
        _pan = Offset.zero;
      });
      return;
    }
    _animFromScale = _scale;
    _animFromPan = _pan;
    _fitAnimController.forward(from: 0.0);
  }

  /// Desktop scroll-wheel zoom anchored precisely to the cursor position.
  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || widget.isCropMode) return;
    _fitAnimController.stop();
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;

    final zoomFactor = delta < 0 ? 1.15 : (1.0 / 1.15);
    final newScale = (_scale * zoomFactor).clamp(
      AppConstants.minCanvasScale,
      AppConstants.maxCanvasScale,
    );
    final effectiveFactor = newScale / _scale;
    if ((effectiveFactor - 1.0).abs() < 0.0001) return;

    final center = Offset(
      _lastViewportSize.width / 2.0,
      _lastViewportSize.height / 2.0,
    );
    final focalFromCenter = event.localPosition - center;
    // Keep the point under the cursor fixed during zoom.
    final newPan =
        focalFromCenter - (focalFromCenter - _pan) * effectiveFactor;

    setState(() {
      _scale = newScale;
      _pan = newPan;
    });
  }

  void _onScaleStart(ScaleStartDetails details) {
    _fitAnimController.stop();
    _gestureStartScale = _scale;
    _gestureStartFocal = details.localFocalPoint;
    _gestureStartPan = _pan;
    _didPanOrScale = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (widget.isCropMode) return;
    final moved = (details.localFocalPoint - _gestureStartFocal).distance;
    if (moved > 3.0 || (details.scale - 1.0).abs() > 0.01) {
      _didPanOrScale = true;
    }

    final newScale = (_gestureStartScale * details.scale).clamp(
      AppConstants.minCanvasScale,
      AppConstants.maxCanvasScale,
    );
    final effectiveFactor = newScale / _gestureStartScale;

    final center = Offset(
      _lastViewportSize.width / 2.0,
      _lastViewportSize.height / 2.0,
    );
    final startFromCenter = _gestureStartFocal - center;
    final currentFromCenter = details.localFocalPoint - center;
    final newPan =
        currentFromCenter - (startFromCenter - _gestureStartPan) * effectiveFactor;

    setState(() {
      _scale = newScale;
      _pan = newPan;
    });
  }

  void _onScaleEnd(ScaleEndDetails _) {
    _didPanOrScale = false;
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studioColors;
    final edit = widget.editState;
    final effectiveRows = edit.effectiveMajorCountY;

    return Container(
      color: studio.canvasBackdrop,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _lastViewportSize = constraints.biggest;
          final pad = widget.isCropMode
              ? 44.0
              : (widget.isFullscreen ? 8.0 : 28.0);
          final usable = Rect.fromLTWH(
            pad,
            pad,
            math.max(1, constraints.maxWidth - pad * 2),
            math.max(1, constraints.maxHeight - pad * 2),
          );

          final rotatedSize = edit.rotatedImageSize;
          final rotatedAspect = rotatedSize.height > 0
              ? rotatedSize.width / rotatedSize.height
              : 1.0;

          final contentAspect =
              widget.isCropMode ? rotatedAspect : edit.outputAspectRatio;

          final frameRect = CoordinateMath.containRect(
            bounds: usable,
            contentAspectRatio: contentAspect,
          );

          return MouseRegion(
            cursor: widget.isSpacePressed
                ? SystemMouseCursors.grab
                : MouseCursor.defer,
            child: Listener(
              onPointerSignal: _handlePointerSignal,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Gesture surface for zoom/pan/single-tap fullscreen (disabled during crop).
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.isCropMode
                        ? null
                        : () {
                            if (!_didPanOrScale) widget.onSingleTap();
                          },
                    onScaleStart: widget.isCropMode ? null : _onScaleStart,
                    onScaleUpdate: widget.isCropMode ? null : _onScaleUpdate,
                    onScaleEnd: widget.isCropMode ? null : _onScaleEnd,
                    child: ClipRect(
                      child: CustomPaint(
                        painter: _ReferenceCanvasPainter(
                          image: widget.previewImage,
                          editState: edit,
                          majorCountY: effectiveRows,
                          baseFrameRect: frameRect,
                          scale: widget.isCropMode ? 1.0 : _scale,
                          pan: widget.isCropMode ? Offset.zero : _pan,
                          isCropMode: widget.isCropMode,
                          paperShadowColor: studio.paperShadow,
                        ),
                      ),
                    ),
                  ),
                  // Interactive crop overlay rendered directly in screen space
                  // with generous outer handle padding (never clipped or blocked).
                  if (widget.isCropMode)
                    Positioned(
                      left: frameRect.left - CropOverlay.handlePad,
                      top: frameRect.top - CropOverlay.handlePad,
                      width: frameRect.width + CropOverlay.handlePad * 2,
                      height: frameRect.height + CropOverlay.handlePad * 2,
                      child: CropOverlay(
                        cropRect: edit.cropRect,
                        imageSize: frameRect.size,
                        sourcePixelSize: Size(
                          rotatedSize.width,
                          rotatedSize.height,
                        ),
                        lockedAspectRatio: widget.lockCropAspectRatio
                            ? (edit.targetPaperSize.targetAspectRatio ??
                                rotatedAspect)
                            : null,
                        onChanged: widget.onCropChanged,
                        onChangeEnd: widget.onCropChangeEnd,
                      ),
                    ),
                  // Subtle info pill (hidden in fullscreen mode).
                  if (!widget.isFullscreen)
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: IgnorePointer(
                        child: _CanvasInfoPill(
                          zoom: widget.isCropMode ? 1.0 : _scale,
                          editState: edit,
                          majorCountY: effectiveRows,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Renders the paper background, shadow, crisp full-resolution `ui.Image`,
/// optional GPU BT.709 grayscale filter, and precision vector `GridPainter`
/// directly on the Impeller GPU canvas with ZERO offscreen `saveLayer` blur.
class _ReferenceCanvasPainter extends CustomPainter {
  const _ReferenceCanvasPainter({
    required this.image,
    required this.editState,
    required this.majorCountY,
    required this.baseFrameRect,
    required this.scale,
    required this.pan,
    required this.isCropMode,
    required this.paperShadowColor,
  });

  final ui.Image image;
  final EditState editState;
  final int majorCountY;
  final Rect baseFrameRect;
  final double scale;
  final Offset pan;
  final bool isCropMode;
  final Color paperShadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2.0, size.height / 2.0);

    canvas.save();
    canvas.translate(center.dx + pan.dx, center.dy + pan.dy);
    canvas.scale(scale, scale);
    canvas.translate(-center.dx, -center.dy);

    // 1. Paper shadow & crisp white sheet behind the image frame.
    final shadowPaint = Paint()
      ..color = paperShadowColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12.0 / math.max(0.5, scale));
    canvas.drawRect(
      baseFrameRect.shift(Offset(0, 6.0 / math.max(0.5, scale))),
      shadowPaint,
    );
    canvas.drawRect(baseFrameRect, Paint()..color = Colors.white);

    // 2. Clip image strictly to the paper/crop frame and draw directly from
    // the full GPU ui.Image texture (no saveLayer, no 1x bitmap caching!).
    canvas.save();
    canvas.clipRect(baseFrameRect);

    final imagePaint = Paint()
      ..isAntiAlias = true
      // Use high-quality bicubic filtering when minifying, crisp medium/high
      // sampling when magnifying so details never turn muddy on Impeller.
      ..filterQuality = scale > 1.0 ? FilterQuality.high : FilterQuality.medium;

    if (editState.isBlackAndWhite) {
      imagePaint.colorFilter = const ColorFilter.matrix(
        AppConstants.bt709GrayscaleMatrix,
      );
    }

    final rawW = image.width.toDouble();
    final rawH = image.height.toDouble();
    final rotDeg = editState.rotationDegrees;
    final rotRad = rotDeg * (math.pi / 180.0);
    final rotatedBounds = CoordinateMath.rotatedBoundingSize(
      Size(rawW, rawH),
      rotDeg,
    );

    if (isCropMode) {
      // Draw the full oriented image fitting baseFrameRect.
      final sx = baseFrameRect.width / math.max(1.0, rotatedBounds.width);
      final sy = baseFrameRect.height / math.max(1.0, rotatedBounds.height);
      final fitScale = math.min(sx, sy);

      canvas.save();
      canvas.translate(baseFrameRect.center.dx, baseFrameRect.center.dy);
      canvas.scale(fitScale, fitScale);
      canvas.rotate(rotRad);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, rawW, rawH),
        Rect.fromCenter(center: Offset.zero, width: rawW, height: rawH),
        imagePaint,
      );
      canvas.restore();
    } else {
      // Map normalized crop rect + FitMode onto baseFrameRect directly.
      final crop = editState.cropRect;
      final cropW = math.max(0.01, crop.width);
      final cropH = math.max(0.01, crop.height);

      final croppedW = rotatedBounds.width * cropW;
      final croppedH = rotatedBounds.height * cropH;
      final fitMode = editState.targetPaperSize.fitMode;

      double drawW;
      double drawH;
      if (editState.targetPaperSize.isOriginal || fitMode == FitMode.stretch) {
        drawW = baseFrameRect.width;
        drawH = baseFrameRect.height;
      } else {
        final srcRatio = croppedW / math.max(1.0, croppedH);
        final dstRatio =
            baseFrameRect.width / math.max(1.0, baseFrameRect.height);
        if (fitMode == FitMode.cover) {
          if (srcRatio > dstRatio) {
            drawH = baseFrameRect.height;
            drawW = drawH * srcRatio;
          } else {
            drawW = baseFrameRect.width;
            drawH = drawW / srcRatio;
          }
        } else {
          final contained = CoordinateMath.containRect(
            bounds: Offset.zero & baseFrameRect.size,
            contentAspectRatio: srcRatio,
          );
          drawW = contained.width;
          drawH = contained.height;
        }
      }

      // Compute transform from rotated-image pixels -> canvas coords.
      final scaleX = drawW / math.max(1.0, croppedW);
      final scaleY = drawH / math.max(1.0, croppedH);

      final cropCenterInRotated = Offset(
        (crop.left + crop.right) * 0.5 * rotatedBounds.width,
        (crop.top + crop.bottom) * 0.5 * rotatedBounds.height,
      );
      final rotatedCenter = Offset(
        rotatedBounds.width * 0.5,
        rotatedBounds.height * 0.5,
      );
      final deltaFromCenter = rotatedCenter - cropCenterInRotated;

      canvas.save();
      canvas.translate(baseFrameRect.center.dx, baseFrameRect.center.dy);
      canvas.scale(scaleX, scaleY);
      canvas.translate(deltaFromCenter.dx, deltaFromCenter.dy);
      canvas.rotate(rotRad);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, rawW, rawH),
        Rect.fromCenter(center: Offset.zero, width: rawW, height: rawH),
        imagePaint,
      );
      canvas.restore();
    }

    canvas.restore(); // End clip to baseFrameRect.

    // 3. Draw precision vector grid aligned to baseFrameRect.
    if (!isCropMode && editState.gridConfig.enabled) {
      canvas.save();
      canvas.translate(baseFrameRect.left, baseFrameRect.top);
      GridPainter(
        config: editState.gridConfig,
        majorCountY: majorCountY,
        currentZoom: scale,
      ).paint(canvas, baseFrameRect.size);
      canvas.restore();
    }

    canvas.restore(); // End zoom/pan transform.
  }

  @override
  bool shouldRepaint(covariant _ReferenceCanvasPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.editState != editState ||
        oldDelegate.majorCountY != majorCountY ||
        oldDelegate.baseFrameRect != baseFrameRect ||
        oldDelegate.scale != scale ||
        oldDelegate.pan != pan ||
        oldDelegate.isCropMode != isCropMode ||
        oldDelegate.paperShadowColor != paperShadowColor;
  }
}

class _CanvasInfoPill extends StatelessWidget {
  const _CanvasInfoPill({
    required this.zoom,
    required this.editState,
    required this.majorCountY,
  });

  final double zoom;
  final EditState editState;
  final int majorCountY;

  @override
  Widget build(BuildContext context) {
    final out = editState.outputPixelSize;
    final gridText = editState.gridConfig.enabled
        ? '${editState.gridConfig.majorCountX}×$majorCountY'
        : 'Grid off';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xB8181A1F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          '${(zoom * 100).round()}%  ·  ${out.width}×${out.height} px  ·  $gridText',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ),
    );
  }
}
