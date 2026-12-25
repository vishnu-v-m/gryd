import 'dart:typed_data';

import 'platform_file_io_stub.dart'
    if (dart.library.io) 'platform_file_io_io.dart'
    if (dart.library.js_interop) 'platform_file_io_web.dart' as impl;

/// Platform-agnostic file reader/writer supporting native disk IO and Web
/// in-memory storage + browser downloads.
abstract final class PlatformFileIo {
  static bool get isDesktop => impl.isDesktopPlatform;
  static bool get isMobile => impl.isMobilePlatform;
  static bool get supportsBackgroundIsolate => impl.supportsBackgroundIsolate;

  static Future<bool> exists(String path) => impl.fileExists(path);

  static Future<({Uint8List bytes, int byteSize, String fileName})> readHeader(
    String path, {
    int maxBytes = 128 * 1024,
  }) =>
      impl.readHeaderBytes(path, maxBytes: maxBytes);

  static Future<Uint8List> readAllBytes(String path) => impl.readAllBytes(path);

  static Future<void> saveBytes({
    required String path,
    required Uint8List bytes,
    required String mimeType,
    required String fileName,
  }) =>
      impl.saveOutputBytes(
        path: path,
        bytes: bytes,
        mimeType: mimeType,
        fileName: fileName,
      );

  static Future<String?> saveThumbnail({
    required String id,
    required Uint8List bytes,
  }) =>
      impl.saveThumbnailBytes(id: id, bytes: bytes);

  static Future<Uint8List?> readThumbnail(String? path) =>
      impl.readThumbnailBytes(path);

  static Future<void> deleteThumbnail(String? path) =>
      impl.deleteThumbnailFile(path);
}
