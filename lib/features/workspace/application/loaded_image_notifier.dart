import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/image_engine/image_loader_service.dart';
import 'package:gryd/features/recent_files/application/recent_files_notifier.dart';
import 'package:gryd/features/recent_files/domain/recent_file_entry.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:path/path.dart' as p;

/// Holds the active decoded GPU preview texture and disposes it cleanly
/// whenever a new image replaces it or the provider is disposed.
class LoadedImageState {
  const LoadedImageState({
    this.bundle,
    this.isLoading = false,
    this.errorMessage,
  });

  final LoadedImageBundle? bundle;
  final bool isLoading;
  final String? errorMessage;
}

final imageLoaderServiceProvider = Provider<ImageLoaderService>((ref) {
  final service = ImageLoaderService();
  ref.onDispose(service.dispose);
  return service;
});

final loadedImageProvider =
    NotifierProvider<LoadedImageNotifier, LoadedImageState>(
  LoadedImageNotifier.new,
);

class LoadedImageNotifier extends Notifier<LoadedImageState> {
  LoadedImageBundle? _activeBundle;

  @override
  LoadedImageState build() {
    ref.onDispose(() {
      _activeBundle?.dispose();
      _activeBundle = null;
    });
    return const LoadedImageState();
  }

  Future<void> openFile(String filePath) async {
    state = LoadedImageState(bundle: _activeBundle, isLoading: true);
    try {
      final loader = ref.read(imageLoaderServiceProvider);
      final newBundle = await loader.loadImage(filePath);

      final previous = _activeBundle;
      _activeBundle = newBundle;
      if (previous != null) {
        loader.tileCache.evictSource(previous.sourcePath);
        previous.dispose();
      }

      state = LoadedImageState(bundle: newBundle);
      ref.read(editStateProvider.notifier).loadNewImage(
            sourcePath: newBundle.sourcePath,
            metadata: newBundle.metadata,
          );
      ref.read(recentFilesProvider.notifier).addEntry(
            RecentFileEntry(
              path: newBundle.sourcePath,
              fileName:
                  newBundle.metadata.fileName ?? p.basename(newBundle.sourcePath),
              width: newBundle.metadata.width,
              height: newBundle.metadata.height,
              format: newBundle.metadata.format,
              openedAtMillis: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    } catch (e) {
      state = LoadedImageState(
        bundle: _activeBundle,
        errorMessage: 'Could not open image: $e',
      );
    }
  }

  /// Closes the currently loaded image, disposes its GPU texture, evicts its
  /// cached tiles, and resets the workspace to the default landing screen.
  void closeImage() {
    final loader = ref.read(imageLoaderServiceProvider);
    final previous = _activeBundle;
    _activeBundle = null;
    if (previous != null) {
      loader.tileCache.evictSource(previous.sourcePath);
      previous.dispose();
    }
    state = const LoadedImageState();
    ref.read(editStateProvider.notifier).clearImage();
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = LoadedImageState(bundle: _activeBundle);
    }
  }
}
