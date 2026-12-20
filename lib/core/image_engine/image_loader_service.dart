import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/image_engine/image_header_reader.dart';
import 'package:gryd/core/image_engine/lru_tile_cache.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';

/// Loaded base preview texture paired with its header-only metadata.
class LoadedImageBundle {
  const LoadedImageBundle({
    required this.sourcePath,
    required this.metadata,
    required this.previewImage,
  });

  final String sourcePath;
  final SourceMetadata metadata;
  final ui.Image previewImage;

  /// Whether the source exceeds the tiled region decode threshold (>4096 px).
  bool get isHugeImage =>
      math.max(metadata.width, metadata.height) >
      AppConstants.tiledDecodeThresholdPx;

  void dispose() {
    previewImage.dispose();
  }
}

/// Manages dual-pipeline image opening:
/// 1. Header-only metadata read (no full bitmap decode).
/// 2. Downsampled GPU texture capped at 2048 px (mobile) / 4096 px (desktop).
/// 3. Bounded LRU tile cache for huge images.
class ImageLoaderService {
  ImageLoaderService({LruTileCache? tileCache})
      : tileCache = tileCache ??
            LruTileCache(
              maxBytes: _isDesktopPlatform
                  ? AppConstants.desktopTileCacheMaxBytes
                  : AppConstants.mobileTileCacheMaxBytes,
            );

  final LruTileCache tileCache;

  static bool get _isDesktopPlatform =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  static int get maxPreviewTextureSize => _isDesktopPlatform
      ? AppConstants.desktopMaxTextureSize
      : AppConstants.mobileMaxTextureSize;

  /// Opens [filePath], reads its header metadata, and decodes a
  /// GPU-friendly downsampled base texture.
  Future<LoadedImageBundle> loadImage(String filePath) async {
    final metadata = await ImageHeaderReader.readFromFile(filePath);
    final file = File(filePath);
    final bytes = await file.readAsBytes();

    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.Codec? codec;
    try {
      // instantiateImageCodecWithSize takes ownership and disposes `buffer`
      // inside its own finally block; do not dispose `buffer` a second time.
      codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (int intrinsicWidth, int intrinsicHeight) {
          final target = _computePreviewDimensions(
            intrinsicWidth,
            intrinsicHeight,
            maxPreviewTextureSize,
          );
          return ui.TargetImageSize(
            width: target.width,
            height: target.height,
          );
        },
      );
      final frame = await codec.getNextFrame();
      return LoadedImageBundle(
        sourcePath: filePath,
        metadata: metadata,
        previewImage: frame.image,
      );
    } finally {
      codec?.dispose();
    }
  }

  /// Computes aspect-preserving target dimensions capped at [maxDimension].
  static ({int width, int height}) _computePreviewDimensions(
    int width,
    int height,
    int maxDimension,
  ) {
    final longest = math.max(width, height);
    if (longest <= maxDimension) {
      return (width: width, height: height);
    }
    final scale = maxDimension / longest;
    return (
      width: math.max(1, (width * scale).round()),
      height: math.max(1, (height * scale).round()),
    );
  }

  void dispose() {
    tileCache.clear();
  }
}
