import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Safe wrapper around `wakelock_plus` keeping the display awake while drawing.
abstract final class WakeLockService {
  static Future<void> setEnabled(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (e) {
      debugPrint('WakeLock toggle unavailable on this platform: $e');
    }
  }
}
