import 'dart:io';
import 'dart:typed_data';

import 'package:gryd/core/image_engine/exif_helper.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Reads image dimensions, format, and EXIF orientation from file headers only,
/// avoiding full bitmap decoding for huge (50–100+ MP) photos.
abstract final class ImageHeaderReader {
  static const int _initialReadBytes = 128 * 1024; // 128 KB covers headers + EXIF

  /// Parses header metadata for the file at [filePath].
  static Future<SourceMetadata> readFromFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Image file does not exist', filePath);
    }

    final byteSize = await file.length();
    final fileName = p.basename(filePath);
    final raf = await file.open();
    try {
      final readLen = byteSize < _initialReadBytes ? byteSize : _initialReadBytes;
      final header = await raf.read(readLen);
      final parsed = parseHeaderBytes(
        header,
        byteSize: byteSize,
        fileName: fileName,
      );
      if (parsed != null) return parsed;
    } finally {
      await raf.close();
    }

    // Fallback for JPEGs whose SOF marker sits past the first 128 KB (e.g., large ICC profile).
    final bytes = await file.readAsBytes();
    final parsed = parseHeaderBytes(
      bytes,
      byteSize: byteSize,
      fileName: fileName,
    );
    if (parsed != null) return parsed;

    final decoder = img.findDecoderForData(bytes);
    if (decoder != null) {
      final info = decoder.startDecode(bytes);
      if (info != null && info.width > 0 && info.height > 0) {
        return SourceMetadata(
          width: info.width,
          height: info.height,
          format: p.extension(filePath).replaceFirst('.', '').toUpperCase(),
          byteSize: byteSize,
          fileName: fileName,
        );
      }
    }

    throw const FormatException(
      'Unsupported or corrupted image file. Supported formats: JPEG, PNG, WebP, BMP.',
    );
  }

  /// Parses JPEG, PNG, WebP, or BMP headers directly from [bytes].
  static SourceMetadata? parseHeaderBytes(
    Uint8List bytes, {
    required int byteSize,
    String? fileName,
  }) {
    if (bytes.length < 16) return null;

    if (_isPng(bytes)) return _parsePng(bytes, byteSize, fileName);
    if (_isJpeg(bytes)) return _parseJpeg(bytes, byteSize, fileName);
    if (_isWebP(bytes)) return _parseWebP(bytes, byteSize, fileName);
    if (_isBmp(bytes)) return _parseBmp(bytes, byteSize, fileName);
    return null;
  }

  static bool _isPng(Uint8List b) =>
      b.length >= 24 &&
      b[0] == 0x89 &&
      b[1] == 0x50 &&
      b[2] == 0x4E &&
      b[3] == 0x47 &&
      b[4] == 0x0D &&
      b[5] == 0x0A &&
      b[6] == 0x1A &&
      b[7] == 0x0A;

  static SourceMetadata? _parsePng(Uint8List b, int byteSize, String? fileName) {
    final view = ByteData.sublistView(b);
    final width = view.getUint32(16, Endian.big);
    final height = view.getUint32(20, Endian.big);
    if (width <= 0 || height <= 0) return null;
    final colorType = b.length > 25 ? b[25] : 6;
    final colorSpace = switch (colorType) {
      0 || 4 => 'Grayscale',
      2 => 'RGB',
      3 => 'Indexed',
      6 => 'RGBA',
      _ => null,
    };
    return SourceMetadata(
      width: width,
      height: height,
      format: 'PNG',
      exifOrientation: 1,
      byteSize: byteSize,
      colorSpace: colorSpace,
      fileName: fileName,
    );
  }

  static bool _isJpeg(Uint8List b) =>
      b.length >= 4 && b[0] == 0xFF && b[1] == 0xD8;

  static SourceMetadata? _parseJpeg(Uint8List b, int byteSize, String? fileName) {
    final orientation = ExifHelper.readJpegOrientation(b);
    var offset = 2;
    while (offset + 4 <= b.length) {
      if (b[offset] != 0xFF) break;
      final marker = b[offset + 1];
      offset += 2;

      if (marker == 0xDA || marker == 0xD9) break;
      if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;

      if (offset + 2 > b.length) break;
      final length = (b[offset] << 8) | b[offset + 1];
      if (length < 2 || offset + length > b.length) break;

      // SOF0..SOF3, SOF5..SOF7, SOF9..SOF11, SOF13..SOF15
      final isSof = (marker >= 0xC0 && marker <= 0xC3) ||
          (marker >= 0xC5 && marker <= 0xC7) ||
          (marker >= 0xC9 && marker <= 0xCB) ||
          (marker >= 0xCD && marker <= 0xCF);
      if (isSof && offset + 8 <= b.length) {
        final view = ByteData.sublistView(b);
        final height = view.getUint16(offset + 3, Endian.big);
        final width = view.getUint16(offset + 5, Endian.big);
        final components = b[offset + 7];
        final colorSpace = components == 1
            ? 'Grayscale'
            : components == 3
                ? 'YCbCr'
                : components == 4
                    ? 'CMYK'
                    : null;
        if (width > 0 && height > 0) {
          return SourceMetadata(
            width: width,
            height: height,
            format: 'JPEG',
            exifOrientation: orientation,
            byteSize: byteSize,
            colorSpace: colorSpace,
            fileName: fileName,
          );
        }
      }
      offset += length;
    }
    return null;
  }

  static bool _isWebP(Uint8List b) =>
      b.length >= 30 &&
      b[0] == 0x52 && // R
      b[1] == 0x49 && // I
      b[2] == 0x46 && // F
      b[3] == 0x46 && // F
      b[8] == 0x57 && // W
      b[9] == 0x45 && // E
      b[10] == 0x42 && // B
      b[11] == 0x50; // P

  static SourceMetadata? _parseWebP(Uint8List b, int byteSize, String? fileName) {
    final chunk = String.fromCharCodes(b.sublist(12, 16));
    final view = ByteData.sublistView(b);
    int? width;
    int? height;

    if (chunk == 'VP8X' && b.length >= 30) {
      width = 1 + (b[24] | (b[25] << 8) | (b[26] << 16));
      height = 1 + (b[27] | (b[28] << 8) | (b[29] << 16));
    } else if (chunk == 'VP8 ' && b.length >= 30) {
      // Lossy VP8 bitstream header check
      if (b[23] == 0x9D && b[24] == 0x01 && b[25] == 0x2A) {
        width = view.getUint16(26, Endian.little) & 0x3FFF;
        height = view.getUint16(28, Endian.little) & 0x3FFF;
      }
    } else if (chunk == 'VP8L' && b.length >= 25) {
      // Lossless VP8L bitstream signature byte 0x2F
      if (b[20] == 0x2F) {
        final bits = view.getUint32(21, Endian.little);
        width = (bits & 0x3FFF) + 1;
        height = ((bits >> 14) & 0x3FFF) + 1;
      }
    }

    if (width == null || height == null || width <= 0 || height <= 0) {
      return null;
    }

    return SourceMetadata(
      width: width,
      height: height,
      format: 'WEBP',
      exifOrientation: 1,
      byteSize: byteSize,
      colorSpace: 'RGBA',
      fileName: fileName,
    );
  }

  static bool _isBmp(Uint8List b) =>
      b.length >= 26 && b[0] == 0x42 && b[1] == 0x4D; // BM

  static SourceMetadata? _parseBmp(Uint8List b, int byteSize, String? fileName) {
    final view = ByteData.sublistView(b);
    final headerSize = view.getUint32(14, Endian.little);
    int width;
    int height;
    if (headerSize == 12 && b.length >= 22) {
      // OS/2 BITMAPCOREHEADER
      width = view.getUint16(18, Endian.little);
      height = view.getUint16(20, Endian.little);
    } else {
      width = view.getInt32(18, Endian.little).abs();
      height = view.getInt32(22, Endian.little).abs();
    }
    if (width <= 0 || height <= 0) return null;
    return SourceMetadata(
      width: width,
      height: height,
      format: 'BMP',
      exifOrientation: 1,
      byteSize: byteSize,
      colorSpace: 'RGB',
      fileName: fileName,
    );
  }
}
