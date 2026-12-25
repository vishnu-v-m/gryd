/// Immutable record representing a favorited reference image with its
/// locally cached thumbnail path.
class FavoriteEntry {
  const FavoriteEntry({
    required this.id,
    required this.path,
    required this.fileName,
    this.thumbnailPath,
    this.width,
    this.height,
    this.format,
    required this.addedAtMillis,
  });

  final String id;
  final String path;
  final String fileName;
  final String? thumbnailPath;
  final int? width;
  final int? height;
  final String? format;
  final int addedAtMillis;

  factory FavoriteEntry.fromJson(Map<String, dynamic> json) {
    return FavoriteEntry(
      id: json['id'] as String,
      path: json['path'] as String,
      fileName: json['fileName'] as String,
      thumbnailPath: json['thumbnailPath'] as String?,
      width: json['width'] as int?,
      height: json['height'] as int?,
      format: json['format'] as String?,
      addedAtMillis: (json['addedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'path': path,
        'fileName': fileName,
        'thumbnailPath': thumbnailPath,
        'width': width,
        'height': height,
        'format': format,
        'addedAtMillis': addedAtMillis,
      };

  /// Deterministic FNV-1a 64-bit hex ID derived from [filePath] for stable
  /// thumbnail filenames across sessions without extra crypto packages.
  static String idForPath(String filePath) {
    var hash = 0x811c9dc5;
    for (final unit in filePath.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final hex = hash.toRadixString(16).padLeft(8, '0');
    return 'fav_${hex}_${filePath.length}';
  }
}
