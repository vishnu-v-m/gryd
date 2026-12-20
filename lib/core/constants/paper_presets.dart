import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Standard measurement units for paper sizes.
enum MeasurementUnit {
  mm('mm'),
  cm('cm'),
  inch('in'),
  px('px');

  const MeasurementUnit(this.symbol);
  final String symbol;

  /// Converts a value in this unit to millimeters at the given [dpi].
  double toMillimeters(double value, int dpi) {
    return switch (this) {
      MeasurementUnit.mm => value,
      MeasurementUnit.cm => value * 10.0,
      MeasurementUnit.inch => value * 25.4,
      MeasurementUnit.px => (value / dpi) * 25.4,
    };
  }

  /// Converts a value in this unit to integer pixels at the given [dpi].
  int toPixels(double value, int dpi) {
    return switch (this) {
      MeasurementUnit.px => value.round().clamp(1, 32768),
      MeasurementUnit.inch => (value * dpi).round().clamp(1, 32768),
      MeasurementUnit.mm => ((value / 25.4) * dpi).round().clamp(1, 32768),
      MeasurementUnit.cm => ((value / 2.54) * dpi).round().clamp(1, 32768),
    };
  }

  /// Converts a millimeter value to this unit at the given [dpi].
  double fromMillimeters(double mm, int dpi) {
    return switch (this) {
      MeasurementUnit.mm => mm,
      MeasurementUnit.cm => mm / 10.0,
      MeasurementUnit.inch => mm / 25.4,
      MeasurementUnit.px => (mm / 25.4) * dpi,
    };
  }
}

/// Paper preset definition in physical millimeters (portrait orientation).
@immutable
class PaperPreset {
  const PaperPreset({
    required this.id,
    required this.name,
    required this.widthMm,
    required this.heightMm,
    required this.group,
  });

  final String id;
  final String name;
  final double widthMm;
  final double heightMm;
  final String group;

  /// Exact portrait aspect ratio (width / height).
  double get portraitAspectRatio => widthMm / heightMm;

  /// Computes pixel width and height for the preset at [dpi].
  ///
  /// When [landscape] is true, width and height are swapped.
  ({int width, int height}) toPixels({
    required int dpi,
    bool landscape = false,
  }) {
    final wMm = landscape ? heightMm : widthMm;
    final hMm = landscape ? widthMm : heightMm;
    return (
      width: math.max(1, ((wMm / 25.4) * dpi).round()),
      height: math.max(1, ((hMm / 25.4) * dpi).round()),
    );
  }
}

/// ISO 216 and common North American paper presets matching the specification.
abstract final class PaperPresets {
  static const String originalId = 'original';
  static const String customId = 'custom';

  static const List<int> commonDpiOptions = [72, 150, 300, 600];

  static const List<PaperPreset> all = [
    PaperPreset(
      id: 'a1',
      name: 'A1',
      widthMm: 594,
      heightMm: 841,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'a2',
      name: 'A2',
      widthMm: 420,
      heightMm: 594,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'a3',
      name: 'A3',
      widthMm: 297,
      heightMm: 420,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'a4',
      name: 'A4',
      widthMm: 210,
      heightMm: 297,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'a5',
      name: 'A5',
      widthMm: 148,
      heightMm: 210,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'a6',
      name: 'A6',
      widthMm: 105,
      heightMm: 148,
      group: 'ISO 216',
    ),
    PaperPreset(
      id: 'us_letter',
      name: 'US Letter',
      widthMm: 215.9,
      heightMm: 279.4,
      group: 'North America',
    ),
    PaperPreset(
      id: 'us_legal',
      name: 'US Legal',
      widthMm: 215.9,
      heightMm: 355.6,
      group: 'North America',
    ),
    PaperPreset(
      id: 'us_tabloid',
      name: 'US Tabloid',
      widthMm: 279.4,
      heightMm: 431.8,
      group: 'North America',
    ),
  ];

  static PaperPreset? byId(String id) {
    for (final preset in all) {
      if (preset.id == id) return preset;
    }
    return null;
  }
}
