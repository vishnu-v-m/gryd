import 'dart:collection';
import 'dart:ui' as ui;

/// Identifier for a decoded high-resolution image region tile.
class TileKey {
  const TileKey({
    required this.sourcePath,
    required this.level,
    required this.col,
    required this.row,
  });

  final String sourcePath;
  final int level;
  final int col;
  final int row;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TileKey &&
          sourcePath == other.sourcePath &&
          level == other.level &&
          col == other.col &&
          row == other.row;

  @override
  int get hashCode => Object.hash(sourcePath, level, col, row);
}

class _CacheEntry {
  _CacheEntry({required this.image, required this.byteSize});

  final ui.Image image;
  final int byteSize;
}

/// Byte-bounded LRU cache for decoded GPU [ui.Image] tiles.
///
/// Guarantees explicit [ui.Image.dispose] on eviction, overwrite, and clear
/// so memory remains strictly within the platform budget (128 MB mobile /
/// 512 MB desktop).
class LruTileCache {
  LruTileCache({required this.maxBytes});

  final int maxBytes;
  final LinkedHashMap<TileKey, _CacheEntry> _entries = LinkedHashMap();
  int _currentBytes = 0;

  int get currentBytes => _currentBytes;
  int get length => _entries.length;

  /// Retrieves a cached tile and marks it as most recently used.
  ui.Image? get(TileKey key) {
    final entry = _entries.remove(key);
    if (entry == null) return null;
    _entries[key] = entry;
    return entry.image;
  }

  /// Inserts or replaces a tile image, evicting oldest entries as needed.
  void put(TileKey key, ui.Image image) {
    final existing = _entries.remove(key);
    if (existing != null) {
      _currentBytes -= existing.byteSize;
      existing.image.dispose();
    }

    final byteSize = image.width * image.height * 4;
    if (byteSize > maxBytes) {
      image.dispose();
      return;
    }

    _entries[key] = _CacheEntry(image: image, byteSize: byteSize);
    _currentBytes += byteSize;
    _evictIfNeeded();
  }

  void _evictIfNeeded() {
    while (_currentBytes > maxBytes && _entries.isNotEmpty) {
      final oldestKey = _entries.keys.first;
      final oldest = _entries.remove(oldestKey)!;
      _currentBytes -= oldest.byteSize;
      oldest.image.dispose();
    }
  }

  /// Removes and disposes all tiles belonging to a specific [sourcePath].
  void evictSource(String sourcePath) {
    final keysToRemove =
        _entries.keys.where((k) => k.sourcePath == sourcePath).toList();
    for (final key in keysToRemove) {
      final entry = _entries.remove(key);
      if (entry != null) {
        _currentBytes -= entry.byteSize;
        entry.image.dispose();
      }
    }
  }

  /// Removes and disposes every cached GPU image handle.
  void clear() {
    for (final entry in _entries.values) {
      entry.image.dispose();
    }
    _entries.clear();
    _currentBytes = 0;
  }
}
