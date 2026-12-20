import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/core/image_engine/image_header_reader.dart';
import 'package:image/image.dart' as img;

void main() {
  group('ImageHeaderReader', () {
    test('reads PNG header dimensions without decoding full bitmap', () {
      final sample = img.Image(width: 64, height: 48);
      final bytes = img.encodePng(sample);

      final meta = ImageHeaderReader.parseHeaderBytes(
        bytes,
        byteSize: bytes.length,
        fileName: 'sample.png',
      );
      expect(meta, isNotNull);
      expect(meta!.format, 'PNG');
      expect(meta.width, 64);
      expect(meta.height, 48);
      expect(meta.exifOrientation, 1);
    });

    test('reads BMP header dimensions', () {
      final sample = img.Image(width: 32, height: 24);
      final bytes = img.encodeBmp(sample);

      final meta = ImageHeaderReader.parseHeaderBytes(
        bytes,
        byteSize: bytes.length,
        fileName: 'sample.bmp',
      );
      expect(meta, isNotNull);
      expect(meta!.format, 'BMP');
      expect(meta.width, 32);
      expect(meta.height, 24);
    });

    test('reads JPEG header dimensions', () {
      final sample = img.Image(width: 80, height: 60);
      final bytes = img.encodeJpg(sample, quality: 95);

      final meta = ImageHeaderReader.parseHeaderBytes(
        bytes,
        byteSize: bytes.length,
        fileName: 'sample.jpg',
      );
      expect(meta, isNotNull);
      expect(meta!.format, 'JPEG');
      expect(meta.width, 80);
      expect(meta.height, 60);
    });

    test('reads WebP lossless header dimensions', () {
      final sample = img.Image(width: 40, height: 30);
      final bytes = img.encodeWebP(sample, lossless: true);

      final meta = ImageHeaderReader.parseHeaderBytes(
        bytes,
        byteSize: bytes.length,
        fileName: 'sample.webp',
      );
      expect(meta, isNotNull);
      expect(meta!.format, 'WEBP');
      expect(meta.width, 40);
      expect(meta.height, 30);
    });

    test('returns null for unrecognized byte data', () {
      final meta = ImageHeaderReader.parseHeaderBytes(
        Uint8List.fromList(List.filled(32, 0)),
        byteSize: 32,
      );
      expect(meta, isNull);
    });
  });
}
