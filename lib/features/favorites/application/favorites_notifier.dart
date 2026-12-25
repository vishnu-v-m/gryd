import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/image_engine/image_source_store.dart';
import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:gryd/features/favorites/application/thumbnail_helper.dart';
import 'package:gryd/features/favorites/domain/favorite_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _favoritesPrefsKey = 'gryd_favorites_v1';

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<FavoriteEntry>>(
  FavoritesNotifier.new,
);

/// Manages persisted favorite reference images and their cached thumbnails.
class FavoritesNotifier extends Notifier<List<FavoriteEntry>> {
  @override
  List<FavoriteEntry> build() {
    _loadFromPrefs();
    return const [];
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_favoritesPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .whereType<Map<String, dynamic>>()
          .map(FavoriteEntry.fromJson)
          .where((e) => !ImageSourceStore.isWebKey(e.path))
          .toList(growable: false);
      state = entries;
    } catch (_) {
      // Corrupt or unavailable preferences safely fall back to empty list.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(state.map((e) => e.toJson()).toList());
      await prefs.setString(_favoritesPrefsKey, encoded);
    } catch (_) {}
  }

  bool isFavorite(String? path) {
    if (path == null || path.isEmpty) return false;
    return state.any((e) => e.path == path);
  }

  /// Adds or removes a photo from favorites. When adding, renders and caches
  /// a lightweight PNG thumbnail from [previewImage].
  ///
  /// Returns `true` if the photo is now favorited, `false` if removed.
  Future<bool> toggleFavorite({
    required String path,
    required String fileName,
    required ui.Image previewImage,
    int? width,
    int? height,
    String? format,
  }) async {
    if (kIsWeb || ImageSourceStore.isWebKey(path)) return false;

    if (isFavorite(path)) {
      await removeByPath(path);
      return false;
    }

    final id = FavoriteEntry.idForPath(path);
    String? thumbnailPath;
    try {
      final thumbBytes = await ThumbnailHelper.createPngThumbnail(previewImage);
      if (thumbBytes != null) {
        thumbnailPath = await PlatformFileIo.saveThumbnail(
          id: id,
          bytes: thumbBytes,
        );
      }
    } catch (_) {
      // Even if thumbnail caching fails, still save the favorite entry.
    }

    final entry = FavoriteEntry(
      id: id,
      path: path,
      fileName: fileName,
      thumbnailPath: thumbnailPath,
      width: width,
      height: height,
      format: format,
      addedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );

    state = <FavoriteEntry>[
      entry,
      ...state.where((e) => e.path != path),
    ];
    await _persist();
    return true;
  }

  /// Removes a single favorite entry and deletes its cached thumbnail.
  Future<void> removeByPath(String path) async {
    final removed = state.where((e) => e.path == path).toList();
    if (removed.isEmpty) return;

    state = state.where((e) => e.path != path).toList(growable: false);
    await _persist();

    for (final entry in removed) {
      await PlatformFileIo.deleteThumbnail(entry.thumbnailPath);
    }
  }

  /// Removes multiple favorite entries matching [paths] and deletes their
  /// cached thumbnails.
  Future<void> removeMany(Set<String> paths) async {
    if (paths.isEmpty) return;
    final removed = state.where((e) => paths.contains(e.path)).toList();
    if (removed.isEmpty) return;

    state =
        state.where((e) => !paths.contains(e.path)).toList(growable: false);
    await _persist();

    for (final entry in removed) {
      await PlatformFileIo.deleteThumbnail(entry.thumbnailPath);
    }
  }
}
