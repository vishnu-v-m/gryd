import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Lightweight EXIF orientation parser and transform helpers.
///
/// Parses orientation tags (1–8) directly from raw JPEG APP1 header bytes
/// without decoding pixel data.
abstract final class ExifHelper {
  /// Extracts the EXIF orientation tag (1–8) from a JPEG byte buffer.
  /// Returns `1` (normal) if absent or not a JPEG with EXIF data.
  static int readJpegOrientation(Uint8List bytes) {
    if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return 1;

    var offset = 2;
    while (offset + 4 <= bytes.length) {
      if (bytes[offset] != 0xFF) break;
      final marker = bytes[offset + 1];
      offset += 2;

      // Start of Scan or End of Image: stop header scanning.
      if (marker == 0xDA || marker == 0xD9) break;
      // Standalone markers without length.
      if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;

      if (offset + 2 > bytes.length) break;
      final length = (bytes[offset] << 8) | bytes[offset + 1];
      if (length < 2 || offset + length > bytes.length) break;

      // APP1 Exif header.
      if (marker == 0xE1 && length >= 14) {
        final exifStart = offset + 2;
        if (bytes[exifStart] == 0x45 && // E
            bytes[exifStart + 1] == 0x78 && // x
            bytes[exifStart + 2] == 0x69 && // i
            bytes[exifStart + 3] == 0x66 && // f
            bytes[exifStart + 4] == 0x00 &&
            bytes[exifStart + 5] == 0x00) {
          final tiffStart = exifStart + 6;
          return _readTiffOrientation(bytes, tiffStart, offset + length);
        }
      }

      offset += length;
    }

    return 1;
  }

  static int _readTiffOrientation(Uint8List bytes, int start, int limit) {
    if (start + 8 > limit) return 1;

    final littleEndian = bytes[start] == 0x49 && bytes[start + 1] == 0x49;
    final bigEndian = bytes[start] == 0x4D && bytes[start + 1] == 0x4D;
    if (!littleEndian && !bigEndian) return 1;

    final view = ByteData.sublistView(bytes);
    final endian = littleEndian ? Endian.little : Endian.big;

    final magic = view.getUint16(start + 2, endian);
    if (magic != 0x002A) return 1;

    final ifdOffset = view.getUint32(start + 4, endian);
    final ifdStart = start + ifdOffset;
    if (ifdStart + 2 > limit) return 1;

    final entryCount = view.getUint16(ifdStart, endian);
    for (var i = 0; i < entryCount; i++) {
      final entryOffset = ifdStart + 2 + i * 12;
      if (entryOffset + 12 > limit) break;
      final tag = view.getUint16(entryOffset, endian);
      if (tag == 0x0112) {
        final value = view.getUint16(entryOffset + 8, endian);
        if (value >= 1 && value <= 8) return value;
        return 1;
      }
    }
    return 1;
  }

  /// Applies EXIF orientation to a decoded [img.Image].
  static img.Image applyExifOrientation(img.Image image, int orientation) {
    return switch (orientation) {
      2 => img.flipHorizontal(image),
      3 => img.copyRotate(image, angle: 180),
      4 => img.flipVertical(image),
      5 => img.flipHorizontal(img.copyRotate(image, angle: 90)),
      6 => img.copyRotate(image, angle: 90),
      7 => img.flipHorizontal(img.copyRotate(image, angle: -90)),
      8 => img.copyRotate(image, angle: -90),
      _ => image,
    };
  }

  /// Applies ITU-R BT.709 luminance grayscale directly in-place on [image]
  /// using fast fixed-point integer math over the raw byte buffer.
  static void applyBt709GrayscaleInPlace(img.Image image) {
    final channels = image.numChannels;
    if (channels < 3) return;
    final data = image.data;
    if (data is img.ImageDataUint8) {
      final bytes = data.data;
      final len = bytes.length;
      for (var i = 0; i + 2 < len; i += channels) {
        final luma =
            (54 * bytes[i] + 183 * bytes[i + 1] + 19 * bytes[i + 2]) >> 8;
        bytes[i] = luma;
        bytes[i + 1] = luma;
        bytes[i + 2] = luma;
      }
      return;
    }
    for (final pixel in image) {
      final luma =
          (0.2126 * pixel.r + 0.7152 * pixel.g + 0.0722 * pixel.b).round();
      final clamped = luma.clamp(0, 255);
      pixel.r = clamped;
      pixel.g = clamped;
      pixel.b = clamped;
    }
  }
}
