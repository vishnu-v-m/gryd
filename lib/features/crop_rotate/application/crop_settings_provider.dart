import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether interactive cropping locks proportions to the active paper preset
/// (or the image's natural aspect ratio when using Original size).
final cropAspectLockProvider =
    NotifierProvider<CropAspectLockNotifier, bool>(CropAspectLockNotifier.new);

class CropAspectLockNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setLocked(bool value) => state = value;
  void toggle() => state = !state;
}
