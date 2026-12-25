import 'dart:typed_data';

bool get isDesktopPlatform => false;
bool get isMobilePlatform => false;
bool get supportsBackgroundIsolate => false;

Future<bool> fileExists(String path) async => false;

Future<({Uint8List bytes, int byteSize, String fileName})> readHeaderBytes(
  String path, {
  int maxBytes = 128 * 1024,
}) =>
    throw UnsupportedError('PlatformFileIo not supported on this platform');

Future<Uint8List> readAllBytes(String path) =>
    throw UnsupportedError('PlatformFileIo not supported on this platform');

Future<void> saveOutputBytes({
  required String path,
  required Uint8List bytes,
  required String mimeType,
  required String fileName,
}) =>
    throw UnsupportedError('PlatformFileIo not supported on this platform');
