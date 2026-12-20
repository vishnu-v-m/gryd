import 'package:material_ui/material_ui.dart';

/// Application-wide constants for Gryd.
abstract final class AppConstants {
  static const String appName = 'Gryd';
  static const String appTagline = 'Offline-first reference grid studio';
  static const String appVersion = '1.1.4';
  static const String authorName = 'Vishnu Vijay';
  static const String githubHandle = '@vishnu-v-m';
  static const String githubProfileUrl = 'https://github.com/vishnu-v-m';
  static const String repositoryName = 'vishnu-v-m/gryd';
  static const String githubRepoUrl = 'https://github.com/vishnu-v-m/gryd';
  static const String githubReleasesUrl =
      'https://github.com/vishnu-v-m/gryd/releases';
  static const String githubIssuesUrl =
      'https://github.com/vishnu-v-m/gryd/issues';
  static const String githubPrivacyPolicyUrl =
      'https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement';
  static const String repositoryDescription =
      'Fast, offline-first, privacy-first cross-platform reference grid studio for artists built with Flutter, Material 3, and Impeller.';

  /// Supported image file extensions (lowercase, without leading dot).
  static const List<String> supportedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'bmp',
  ];

  /// GPU base texture dimension limits.
  static const int mobileMaxTextureSize = 2048;
  static const int desktopMaxTextureSize = 4096;

  /// Tiled region decode threshold and tile dimensions.
  static const int tiledDecodeThresholdPx = 4096;
  static const int defaultTileSizePx = 512;
  static const int desktopTileSizePx = 1024;

  /// Bounded LRU tile cache capacities in bytes.
  static const int mobileTileCacheMaxBytes = 128 * 1024 * 1024; // 128 MB
  static const int desktopTileCacheMaxBytes = 512 * 1024 * 1024; // 512 MB

  /// Export memory guardrail thresholds (megapixels).
  static const double mobileExtremeExportMpThreshold = 36.0;
  static const double desktopExtremeExportMpThreshold = 100.0;

  /// Undo/Redo history cap.
  static const int maxUndoHistory = 60;

  /// Adaptive layout breakpoints (logical pixels).
  static const double desktopBreakpoint = 840.0;
  static const double inspectorWidth = 320.0;

  /// Minimum interactive touch target size (Material 3 / mobile).
  static const double minTouchTargetSize = 48.0;

  /// Maximum zoom factor on the reference canvas.
  static const double minCanvasScale = 0.1;
  static const double maxCanvasScale = 16.0;

  /// ITU-R BT.709 luminance grayscale matrix for GPU zero-copy B&W preview.
  static const List<double> bt709GrayscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ];

  /// Curated high-contrast artist grid colors.
  static const List<ArtistColorPreset> curatedGridColors = [
    ArtistColorPreset(label: 'Red', color: Color(0xFFE53935)),
    ArtistColorPreset(label: 'Cyan', color: Color(0xFF00BCD4)),
    ArtistColorPreset(label: 'Black', color: Color(0xFF111111)),
    ArtistColorPreset(label: 'White', color: Color(0xFFFFFFFF)),
    ArtistColorPreset(label: 'Gray', color: Color(0xFF9E9E9E)),
    ArtistColorPreset(label: 'Yellow', color: Color(0xFFFFD600)),
  ];
}

/// Named curated color preset for grid lines.
@immutable
class ArtistColorPreset {
  const ArtistColorPreset({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;
}
