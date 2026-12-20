import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/features/crop_rotate/presentation/crop_overlay.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dragging corner and interior on full image updates cropRect', (tester) async {
    NormalizedRect latest = NormalizedRect.full;
    NormalizedRect? ended;

    Widget buildHost(NormalizedRect rect) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CropOverlay(
              cropRect: rect,
              imageSize: const Size(400, 300),
              sourcePixelSize: const Size(4000, 3000),
              lockedAspectRatio: null,
              onChanged: (next) => latest = next,
              onChangeEnd: (finalRect) => ended = finalRect,
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildHost(latest));

    // Drag the top-left corner inward by (+80, +60).
    final topLeft = tester.getTopLeft(find.byType(CropOverlay)) +
        const Offset(CropOverlay.handlePad, CropOverlay.handlePad);
    await tester.dragFrom(topLeft, const Offset(80, 60));
    await tester.pump();

    expect(latest.left, closeTo(0.2, 0.02));
    expect(latest.top, closeTo(0.2, 0.02));
    expect(latest.right, closeTo(1.0, 0.01));
    expect(latest.bottom, closeTo(1.0, 0.01));
    expect(ended, isNotNull);

    // Reset to full and verify dragging inside draws a new crop box.
    latest = NormalizedRect.full;
    ended = null;
    await tester.pumpWidget(buildHost(latest));

    final startInside = tester.getTopLeft(find.byType(CropOverlay)) +
        const Offset(CropOverlay.handlePad + 60, CropOverlay.handlePad + 60);
    await tester.dragFrom(startInside, const Offset(200, 150));
    await tester.pump();

    expect(latest.isFull, isFalse);
    expect(latest.width, greaterThan(0.4));
    expect(latest.height, greaterThan(0.4));
    expect(ended, isNotNull);
  });

  testWidgets('keeps aspect ratio locked when dragging corner handle', (tester) async {
    NormalizedRect latest = NormalizedRect.full;
    const imageSize = Size(400, 300); // 4:3 ratio
    const targetRatio = 4.0 / 3.0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CropOverlay(
              cropRect: latest,
              imageSize: imageSize,
              sourcePixelSize: const Size(4000, 3000),
              lockedAspectRatio: targetRatio,
              onChanged: (next) => latest = next,
              onChangeEnd: (_) {},
            ),
          ),
        ),
      ),
    );

    // Drag top-left corner with a non-4:3 gesture delta (+100, +20).
    final topLeft = tester.getTopLeft(find.byType(CropOverlay)) +
        const Offset(CropOverlay.handlePad, CropOverlay.handlePad);
    await tester.dragFrom(topLeft, const Offset(100, 20));
    await tester.pump();

    final actualW = latest.width * imageSize.width;
    final actualH = latest.height * imageSize.height;
    expect(actualW / actualH, closeTo(targetRatio, 0.02));
  });
}
