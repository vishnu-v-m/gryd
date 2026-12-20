import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gryd/core/image_engine/image_loader_service.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads image without double-disposing ImmutableBuffer', () async {
    final tempDir = await Directory.systemTemp.createTemp('grid_gen_loader_');
    addTearDown(() => tempDir.delete(recursive: true));

    final sample = img.Image(width: 120, height: 80);
    img.fill(sample, color: img.ColorRgba8(40, 120, 200, 255));
    final filePath = p.join(tempDir.path, 'test.png');
    await File(filePath).writeAsBytes(img.encodePng(sample));

    final service = ImageLoaderService();
    addTearDown(service.dispose);

    final bundle = await service.loadImage(filePath);
    addTearDown(bundle.dispose);

    expect(bundle.metadata.width, 120);
    expect(bundle.metadata.height, 80);
    expect(bundle.previewImage.width, 120);
    expect(bundle.previewImage.height, 80);
  });
}
