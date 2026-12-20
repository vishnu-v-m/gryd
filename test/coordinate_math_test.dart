import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/core/utils/coordinate_math.dart';

void main() {
  group('CoordinateMath', () {
    test('rotatedBoundingSize swaps dimensions cleanly at 90 degrees', () {
      final res = CoordinateMath.rotatedBoundingSize(const Size(400, 200), 90);
      expect(res.width, closeTo(200, 0.01));
      expect(res.height, closeTo(400, 0.01));
    });

    test('decomposeRotation separates quarter turns and fine angle', () {
      final a = CoordinateMath.decomposeRotation(95);
      expect(a.quarterTurns, 1);
      expect(a.fineDegrees, closeTo(5, 0.001));

      final b = CoordinateMath.decomposeRotation(350);
      expect(b.quarterTurns, 0);
      expect(b.fineDegrees, closeTo(-10, 0.001));
    });

    test('rowIndexToLabel formats A-Z and multi-letter AA', () {
      expect(CoordinateMath.rowIndexToLabel(0), 'A');
      expect(CoordinateMath.rowIndexToLabel(25), 'Z');
      expect(CoordinateMath.rowIndexToLabel(26), 'AA');
      expect(CoordinateMath.rowIndexToLabel(27), 'AB');
    });

    test('squareRowsForColumns matches aspect ratio', () {
      expect(
        CoordinateMath.squareRowsForColumns(columns: 6, aspectRatio: 0.75),
        8,
      );
      expect(
        CoordinateMath.squareRowsForColumns(columns: 10, aspectRatio: 2.0),
        5,
      );
    });

    test('estimateRgbaMemoryMb computes A1 300 DPI accurately', () {
      final mb = CoordinateMath.estimateRgbaMemoryMb(7016, 9933);
      expect(mb, closeTo(265.8, 1.0));
    });
  });
}
