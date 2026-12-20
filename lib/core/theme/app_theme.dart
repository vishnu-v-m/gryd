import 'package:material_ui/material_ui.dart';

/// Custom studio surface colors extending Material 3 themes.
@immutable
class StudioColors extends ThemeExtension<StudioColors> {
  const StudioColors({
    required this.canvasBackdrop,
    required this.panelBorder,
    required this.paperShadow,
  });

  final Color canvasBackdrop;
  final Color panelBorder;
  final Color paperShadow;

  static const light = StudioColors(
    canvasBackdrop: Color(0xFFDCDDE0),
    panelBorder: Color(0xFFC8CBD0),
    paperShadow: Color(0x33000000),
  );

  static const dark = StudioColors(
    canvasBackdrop: Color(0xFF1A1B1E),
    panelBorder: Color(0xFF2F3238),
    paperShadow: Color(0x66000000),
  );

  static const amoled = StudioColors(
    canvasBackdrop: Color(0xFF000000),
    panelBorder: Color(0xFF1E1E1E),
    paperShadow: Color(0x99000000),
  );

  @override
  StudioColors copyWith({
    Color? canvasBackdrop,
    Color? panelBorder,
    Color? paperShadow,
  }) {
    return StudioColors(
      canvasBackdrop: canvasBackdrop ?? this.canvasBackdrop,
      panelBorder: panelBorder ?? this.panelBorder,
      paperShadow: paperShadow ?? this.paperShadow,
    );
  }

  @override
  StudioColors lerp(covariant ThemeExtension<StudioColors>? other, double t) {
    if (other is! StudioColors) return this;
    return StudioColors(
      canvasBackdrop: Color.lerp(canvasBackdrop, other.canvasBackdrop, t)!,
      panelBorder: Color.lerp(panelBorder, other.panelBorder, t)!,
      paperShadow: Color.lerp(paperShadow, other.paperShadow, t)!,
    );
  }
}

/// Material 3 themes for Gryd.
///
/// Uses zero network font fetching; typography relies on bundled/system fonts.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF3A6EA5);

  static ThemeData light({ColorScheme? dynamicScheme}) {
    final scheme = (dynamicScheme ??
            ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.light,
            ))
        .copyWith(brightness: Brightness.light);
    return _buildTheme(scheme, StudioColors.light);
  }

  static ThemeData dark({ColorScheme? dynamicScheme}) {
    final scheme = (dynamicScheme ??
            ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.dark,
            ))
        .copyWith(brightness: Brightness.dark);
    return _buildTheme(scheme, StudioColors.dark);
  }

  static ThemeData amoled({ColorScheme? dynamicScheme}) {
    final base = (dynamicScheme ??
            ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.dark,
            ))
        .copyWith(
      brightness: Brightness.dark,
      surface: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0A0A0A),
      surfaceContainer: const Color(0xFF101010),
      surfaceContainerHigh: const Color(0xFF161616),
      surfaceContainerHighest: const Color(0xFF1E1E1E),
    );
    return _buildTheme(base, StudioColors.amoled);
  }

  static ThemeData _buildTheme(ColorScheme scheme, StudioColors studio) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      extensions: [studio],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLow,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: studio.panelBorder, width: 0.75),
        ),
      ),
      sliderTheme: SliderThemeData(
        showValueIndicator: ShowValueIndicator.onlyForContinuous,
        trackHeight: 4,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white12 : Colors.black12,
        space: 1,
        thickness: 1,
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 450),
      ),
    );
  }
}

extension StudioColorsX on BuildContext {
  StudioColors get studioColors =>
      Theme.of(this).extension<StudioColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? StudioColors.dark
          : StudioColors.light);
}
