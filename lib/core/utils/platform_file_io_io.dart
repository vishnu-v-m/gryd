import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

Future<String?> saveThumbnailBytes({
  required String id,
  required Uint8List bytes,
}) async {
  final supportDir = await getApplicationSupportDirectory();
  final thumbsDir = Directory(p.join(supportDir.path, 'favorite_thumbs'));
  await thumbsDir.create(recursive: true);
  final outPath = p.join(thumbsDir.path, '$id.png');
  final file = File(outPath);
  await file.writeAsBytes(bytes, flush: true);
  return outPath;
}

Future<Uint8List?> readThumbnailBytes(String? path) async {
  if (path == null || path.isEmpty) return null;
  final file = File(path);
  if (!await file.exists()) return null;
  return file.readAsBytes();
}

Future<void> deleteThumbnailFile(String? path) async {
  if (path == null || path.isEmpty) return;
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {}
}
