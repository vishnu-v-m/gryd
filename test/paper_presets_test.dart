import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/core/constants/paper_presets.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';

void main() {
  group('PaperPresets DPI calculations', () {
    test('A1 through A6 match reference pixel dimensions at 150 & 300 DPI', () {
      final expected = <String, ({int w150, int h150, int w300, int h300})>{
        'a1': (w150: 3508, h150: 4967, w300: 7016, h300: 9933),
        'a2': (w150: 2480, h150: 3508, w300: 4961, h300: 7016),
        'a3': (w150: 1754, h150: 2480, w300: 3508, h300: 4961),
        'a4': (w150: 1240, h150: 1754, w300: 2480, h300: 3508),
        'a5': (w150: 874, h150: 1240, w300: 1748, h300: 2480),
        'a6': (w150: 620, h150: 874, w300: 1240, h300: 1748),
      };

      for (final entry in expected.entries) {
        final preset = PaperPresets.byId(entry.key)!;
        final p150 = preset.toPixels(dpi: 150);
        final p300 = preset.toPixels(dpi: 300);
        expect(p150.width, entry.value.w150, reason: '${entry.key} 150 DPI width');
        expect(p150.height, entry.value.h150, reason: '${entry.key} 150 DPI height');
        expect(p300.width, entry.value.w300, reason: '${entry.key} 300 DPI width');
        expect(p300.height, entry.value.h300, reason: '${entry.key} 300 DPI height');
      }
    });

    test('US Letter, Legal, and Tabloid match reference pixels', () {
      final letter = PaperPresets.byId('us_letter')!.toPixels(dpi: 300);
      expect(letter.width, 2550);
      expect(letter.height, 3300);

      final legal = PaperPresets.byId('us_legal')!.toPixels(dpi: 300);
      expect(legal.width, 2550);
      expect(legal.height, 4200);

      final tabloid = PaperPresets.byId('us_tabloid')!.toPixels(dpi: 300);
      expect(tabloid.width, 3300);
      expect(tabloid.height, 5100);
    });

    test('Portrait / Landscape orientation swaps width and height', () {
      final preset = PaperPresets.byId('a4')!;
      final portrait = preset.toPixels(dpi: 300, landscape: false);
      final landscape = preset.toPixels(dpi: 300, landscape: true);
      expect(landscape.width, portrait.height);
      expect(landscape.height, portrait.width);
    });

    test('Custom paper size resolves unit conversions accurately', () {
      const cfg = PaperSizeConfig(
        presetId: PaperPresets.customId,
        customWidth: 8.5,
        customHeight: 11.0,
        unit: MeasurementUnit.inch,
        dpi: 300,
      );
      final size = cfg.resolvePixelSize(croppedWidth: 1000, croppedHeight: 1000);
      expect(size.width, 2550);
      expect(size.height, 3300);
    });
  });
}
