import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

bool get isDesktopPlatform =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;

bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;

bool get supportsBackgroundIsolate => true;

Future<bool> fileExists(String path) => File(path).exists();

Future<({Uint8List bytes, int byteSize, String fileName})> readHeaderBytes(
  String path, {
  int maxBytes = 128 * 1024,
}) async {
  final file = File(path);
  if (!await file.exists()) {
    throw FileSystemException('Image file does not exist', path);
  }
  final byteSize = await file.length();
  final fileName = p.basename(path);
  final raf = await file.open();
  try {
    final len = byteSize < maxBytes ? byteSize : maxBytes;
    final bytes = await raf.read(len);
    return (bytes: bytes, byteSize: byteSize, fileName: fileName);
  } finally {
    await raf.close();
  }
}

Future<Uint8List> readAllBytes(String path) => File(path).readAsBytes();

Future<void> saveOutputBytes({
  required String path,
  required Uint8List bytes,
  required String mimeType,
  required String fileName,
}) async {
  final outFile = File(path);
  await outFile.parent.create(recursive: true);
  await outFile.writeAsBytes(bytes, flush: true);
}
