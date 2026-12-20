import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/image_engine/image_source_store.dart';
import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Cross-platform, privacy-preserving file open/save abstraction.
///
/// Uses:
/// - Android Photo Picker (`image_picker`) & Storage Access Framework (`file_selector`)
/// - iOS PHPicker (`image_picker`) & UIDocumentPicker (`file_selector`)
/// - Desktop native Open/Save dialogs (`file_selector`)
/// - Web browser file picker + in-memory store (`ImageSourceStore`)
abstract final class FileAccessService {
  static final ImagePicker _imagePicker = ImagePicker();

  static bool get isDesktop => PlatformFileIo.isDesktop;

  static bool get isMobile => PlatformFileIo.isMobile;

  static bool isSupportedImagePath(String filePath) {
    final ext = p.extension(filePath).toLowerCase().replaceFirst('.', '');
    return AppConstants.supportedExtensions.contains(ext);
  }

  /// Registers a picked/dropped [XFile] on Web into [ImageSourceStore] and
  /// returns its synthetic key, or returns [XFile.path] on native platforms.
  static Future<String> resolveXFilePath(XFile file) async {
    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      final name = file.name.isNotEmpty ? file.name : 'image';
      return ImageSourceStore.put(fileName: name, bytes: bytes);
    }
    return file.path;
  }

  /// Opens a reference image via the system Photo Picker (mobile) or native
  /// file dialog (desktop / web).
  static Future<String?> pickImageFromGallery() async {
    if (isDesktop || kIsWeb) return pickImageFromFiles();
    final xfile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: true,
    );
    return xfile?.path;
  }

  /// Opens a reference image via the native document/file picker
  /// (ideal for raw BMP or huge uncompressed files).
  static Future<String?> pickImageFromFiles() async {
    const typeGroup = XTypeGroup(
      label: 'Images',
      extensions: AppConstants.supportedExtensions,
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) return null;
    return resolveXFilePath(file);
  }

  /// Prompts the user for an export output path (desktop Save dialog or
  /// app-documents temp path when saving to gallery on mobile).
  static Future<String?> pickSaveLocation({
    required String suggestedFileName,
    required String extension,
    bool preferGalleryTemp = false,
  }) async {
    if (kIsWeb) {
      return suggestedFileName;
    }

    if (preferGalleryTemp && isMobile) {
      final dir = await getTemporaryDirectory();
      return p.join(dir.path, suggestedFileName);
    }

    if (isDesktop) {
      final location = await getSaveLocation(
        suggestedName: suggestedFileName,
        acceptedTypeGroups: [
          XTypeGroup(
            label: extension.toUpperCase(),
            extensions: [extension],
          ),
        ],
      );
      if (location == null) return null;
      final path = location.path;
      if (p.extension(path).isEmpty) return '$path.$extension';
      return path;
    }

    // Mobile fallback when saving directly to app documents exports folder.
    final docsDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(docsDir.path, 'exports'));
    await exportDir.create(recursive: true);
    return p.join(exportDir.path, suggestedFileName);
  }

  /// Saves an exported image file into the system Photo Library / Gallery.
  static Future<void> saveToGallery(String filePath) async {
    if (kIsWeb) return;
    await Gal.putImage(filePath, album: AppConstants.appName);
  }
}
