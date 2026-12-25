/// Immutable record representing a recently opened reference image.
class RecentFileEntry {
  const RecentFileEntry({
    required this.path,
    required this.fileName,
    this.width,
    this.height,
    this.format,
    required this.openedAtMillis,
  });

  final String path;
  final String fileName;
  final int? width;
  final int? height;
  final String? format;
  final int openedAtMillis;

  factory RecentFileEntry.fromJson(Map<String, dynamic> json) {
    return RecentFileEntry(
      path: json['path'] as String,
      fileName: json['fileName'] as String,
      width: json['width'] as int?,
      height: json['height'] as int?,
      format: json['format'] as String?,
      openedAtMillis: (json['openedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'path': path,
        'fileName': fileName,
        'width': width,
        'height': height,
        'format': format,
        'openedAtMillis': openedAtMillis,
      };
}
