import 'dart:js_interop';
import 'dart:typed_data';

import 'package:gryd/core/image_engine/image_source_store.dart';
import 'package:web/web.dart' as web;

bool get isDesktopPlatform => false;
bool get isMobilePlatform => false;
bool get supportsBackgroundIsolate => false;

Future<bool> fileExists(String path) async =>
    ImageSourceStore.get(path) != null;

Future<({Uint8List bytes, int byteSize, String fileName})> readHeaderBytes(
  String path, {
  int maxBytes = 128 * 1024,
}) async {
  final entry = ImageSourceStore.get(path);
  if (entry == null) {
    throw StateError('Uploaded image bytes are no longer in memory.');
  }
  final len = entry.bytes.length < maxBytes ? entry.bytes.length : maxBytes;
  return (
    bytes: Uint8List.sublistView(entry.bytes, 0, len),
    byteSize: entry.bytes.length,
    fileName: entry.fileName,
  );
}

Future<Uint8List> readAllBytes(String path) async {
  final entry = ImageSourceStore.get(path);
  if (entry == null) {
    throw StateError('Uploaded image bytes are no longer in memory.');
  }
  return entry.bytes;
}

Future<void> saveOutputBytes({
  required String path,
  required Uint8List bytes,
  required String mimeType,
  required String fileName,
}) async {
  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  // Defer revocation so Safari/Firefox finish starting large blob downloads.
  Future<void>.delayed(const Duration(seconds: 5), () {
    web.URL.revokeObjectURL(url);
  });
}

Future<String?> saveThumbnailBytes({
  required String id,
  required Uint8List bytes,
}) async =>
    null;

Future<Uint8List?> readThumbnailBytes(String? path) async => null;

Future<void> deleteThumbnailFile(String? path) async {}
