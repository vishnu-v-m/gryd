import 'dart:typed_data';

/// In-memory byte store used on Web (where `dart:io` `File` paths do not exist).
///
/// Maps synthetic `web://` source keys stored in `EditState.sourcePath` to the
/// original unmodified image bytes uploaded by the user.
abstract final class ImageSourceStore {
  static final Map<String, ({String fileName, Uint8List bytes})> _entries = {};
  static int _counter = 0;

  static bool isWebKey(String path) => path.startsWith('web://');

  /// Stores [bytes] under a unique key and returns that synthetic key.
  static String put({
    required String fileName,
    required Uint8List bytes,
  }) {
    // Keep only the active web image to avoid retaining old large buffers.
    _entries.clear();
    _counter += 1;
    final key = 'web://$_counter/$fileName';
    _entries[key] = (fileName: fileName, bytes: bytes);
    return key;
  }

  static ({String fileName, Uint8List bytes})? get(String key) => _entries[key];

  static void clear() => _entries.clear();
}
