import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/features/settings/domain/app_settings.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';

void main() {
  test('EditState JSON round-trip succeeds with nested SourceMetadata', () {
    const state = EditState(
      sourcePath: 'C:/photos/sample.jpg',
      sourceMetadata: SourceMetadata(
        width: 4000,
        height: 3000,
        format: 'JPEG',
        exifOrientation: 6,
        byteSize: 17000000,
        colorSpace: 'YCbCr',
        fileName: 'sample.jpg',
      ),
      rotationDegrees: 12.5,
      cropRect: NormalizedRect(left: 0.1, top: 0.15, right: 0.9, bottom: 0.85),
      targetPaperSize: PaperSizeConfig(presetId: 'a4', dpi: 300),
      isBlackAndWhite: true,
      gridConfig: GridConfig(
        majorColorValue: 0xFFE53935,
        subGridEnabled: true,
        subGridDivisions: 5,
        subColorValue: 0xFF00BCD4,
      ),
    );

    final json = state.toJson();
    expect(json['sourceMetadata'], isA<Map<String, dynamic>>());
    expect(json['cropRect'], isA<Map<String, dynamic>>());
    expect(json['targetPaperSize'], isA<Map<String, dynamic>>());
    expect(json['gridConfig'], isA<Map<String, dynamic>>());

    final restored = EditState.fromJson(json);
    expect(restored, equals(state));
    expect(restored.gridConfig.majorColorValue, 0xFFE53935);
    expect(restored.gridConfig.subColorValue, 0xFF00BCD4);
  });

  test('AppSettings JSON round-trip succeeds with nested GridConfig', () {
    const settings = AppSettings(
      themeMode: AppThemeMode.amoled,
      defaultGridConfig: GridConfig(
        majorColorValue: 0xFFFFFFFF,
        subColorValue: 0xFFFFD600,
      ),
    );
    final json = settings.toJson();
    expect(json['defaultGridConfig'], isA<Map<String, dynamic>>());
    expect(AppSettings.fromJson(json), equals(settings));
  });
}
