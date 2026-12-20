import 'desktop_window_service_stub.dart'
    if (dart.library.io) 'desktop_window_service_io.dart' as impl;

/// Configures desktop window title, minimum size, and persisted bounds.
///
/// Safe no-op on Web and mobile platforms.
abstract final class DesktopWindowService {
  static Future<void> initialize() => impl.initializeDesktopWindow();
}
