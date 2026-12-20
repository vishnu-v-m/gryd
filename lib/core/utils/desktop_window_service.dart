import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

/// Configures desktop window title, minimum size, and persisted bounds
/// using `window_manager` (nativeapi 0.7.x).
abstract final class DesktopWindowService {
  static const _keyWidth = 'window_width';
  static const _keyHeight = 'window_height';

  static Future<void> initialize() async {
    if (kIsWeb ||
        !(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      return;
    }

    try {
      final window = WindowManager.instance.getCurrent();
      if (window == null) return;

      final prefs = await SharedPreferences.getInstance();
      final savedW = prefs.getDouble(_keyWidth) ?? 1280.0;
      final savedH = prefs.getDouble(_keyHeight) ?? 800.0;

      window.title = AppConstants.appName;
      window.minimumSize = const Size(760, 520).toNative();
      window.setSize(
        Size(savedW.clamp(760, 4096), savedH.clamp(520, 4096)).toNative(),
        false,
      );
      window.center();
      window.show();

      WindowManager.instance.addListener((event) {
        if (event is WindowResizedEvent) {
          final size = event.newSize.toSize();
          if (size.width >= 760 && size.height >= 520) {
            prefs.setDouble(_keyWidth, size.width);
            prefs.setDouble(_keyHeight, size.height);
          }
        }
      });
    } catch (e) {
      debugPrint('DesktopWindowService init skipped: $e');
    }
  }
}
