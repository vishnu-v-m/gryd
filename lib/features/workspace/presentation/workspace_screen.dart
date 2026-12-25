import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/utils/file_access_service.dart';
import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:gryd/features/crop_rotate/application/crop_settings_provider.dart';
import 'package:gryd/features/crop_rotate/presentation/crop_rotate_controls.dart';
import 'package:gryd/features/export/presentation/export_dialog.dart';
import 'package:gryd/features/favorites/application/favorites_notifier.dart';
import 'package:gryd/features/favorites/presentation/favorites_screen.dart';
import 'package:gryd/features/recent_files/application/recent_files_notifier.dart';
import 'package:gryd/features/recent_files/domain/recent_file_entry.dart';
import 'package:gryd/features/settings/presentation/settings_dialog.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:gryd/features/workspace/application/loaded_image_notifier.dart';
import 'package:gryd/features/workspace/presentation/widgets/canvas_viewport.dart';
import 'package:gryd/features/workspace/presentation/widgets/empty_workspace.dart';
import 'package:gryd/features/workspace/presentation/widgets/grid_controls_sheet.dart';
import 'package:gryd/features/workspace/presentation/widgets/inspector_panel.dart';
import 'package:gryd/features/workspace/presentation/widgets/paper_size_controls.dart';
import 'package:material_ui/material_ui.dart';

/// Main adaptive workspace screen.
///
/// - Mobile (`< 840dp`): full-bleed canvas, compact top bar, bottom toolbar
///   launching Material 3 modal bottom sheets (minimum 48×48 dp targets).
/// - Desktop & Tablet (`>= 840dp`): persistent collapsible 320px right-hand
///   inspector panel, drag-and-drop import, cursor-anchored scroll zoom,
///   spacebar+drag pan, and full desktop keyboard shortcuts.
class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  final CanvasViewportController _viewportController =
      CanvasViewportController();
  final FocusNode _keyboardFocusNode = FocusNode();

  bool _isInspectorVisible = true;
  bool _isCropMode = false;
  bool _isFullscreen = false;
  bool _isDraggingOver = false;
  bool _isSpacePressed = false;

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Future<void> _openGallery() async {
    final path = await FileAccessService.pickImageFromGallery();
    if (path != null && mounted) {
      await ref.read(loadedImageProvider.notifier).openFile(path);
      setState(() => _isCropMode = false);
    }
  }

  Future<void> _openFiles() async {
    final path = await FileAccessService.pickImageFromFiles();
    if (path != null && mounted) {
      await ref.read(loadedImageProvider.notifier).openFile(path);
      setState(() => _isCropMode = false);
    }
  }

  Future<void> _openFavorites() async {
    final path = await FavoritesScreen.pickFavorite(context);
    if (path != null && mounted) {
      await ref.read(loadedImageProvider.notifier).openFile(path);
      if (mounted) {
        setState(() => _isCropMode = false);
      }
    }
  }

  Future<void> _toggleCurrentFavorite() async {
    final bundle = ref.read(loadedImageProvider).bundle;
    if (bundle == null) return;
    final added = await ref.read(favoritesProvider.notifier).toggleFavorite(
          path: bundle.sourcePath,
          fileName: bundle.metadata.fileName ?? bundle.sourcePath,
          previewImage: bundle.previewImage,
          width: bundle.metadata.width,
          height: bundle.metadata.height,
          format: bundle.metadata.format,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? 'Added to favourites' : 'Removed from favourites',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _closeImage() {
    ref.read(loadedImageProvider.notifier).closeImage();
    setState(() {
      _isCropMode = false;
      _isFullscreen = false;
    });
  }

  Future<void> _openRecent(RecentFileEntry entry) async {
    final exists = await PlatformFileIo.exists(entry.path);
    if (!mounted) return;
    if (exists) {
      await ref.read(loadedImageProvider.notifier).openFile(entry.path);
      if (mounted) {
        setState(() => _isCropMode = false);
      }
      return;
    }

    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('File not found'),
        content: Text(
          '"${entry.fileName}" could not be found on this device. Would you like to remove it from Recent files?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove == true && mounted) {
      ref.read(recentFilesProvider.notifier).removeByPath(entry.path);
    }
  }

  Future<void> _confirmRemoveRecent(RecentFileEntry entry) async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove from recents?'),
        content: Text(
          'Remove "${entry.fileName}" from your recent files history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove == true && mounted) {
      ref.read(recentFilesProvider.notifier).removeByPath(entry.path);
    }
  }

  void _openExportDialog() {
    final edit = ref.read(editStateProvider).current;
    if (!edit.hasImage) return;
    ExportDialog.show(
      context,
      referenceViewportSize: _viewportController.referenceViewportSize,
    );
  }

  Future<void> _handleDrop(DropDoneDetails details) async {
    setState(() => _isDraggingOver = false);
    for (final file in details.files) {
      final candidateName = file.name.isNotEmpty ? file.name : file.path;
      if (FileAccessService.isSupportedImagePath(candidateName) ||
          FileAccessService.isSupportedImagePath(file.path)) {
        final resolvedPath = await FileAccessService.resolveXFilePath(file);
        if (!mounted) return;
        await ref.read(loadedImageProvider.notifier).openFile(resolvedPath);
        if (mounted) {
          setState(() => _isCropMode = false);
        }
        return;
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unsupported file. Please drop a JPEG, PNG, WebP, or BMP image.'),
        ),
      );
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.space) {
      final pressed = event is KeyDownEvent || event is KeyRepeatEvent;
      if (pressed != _isSpacePressed) {
        setState(() => _isSpacePressed = pressed);
      }
      return KeyEventResult.handled;
    }

    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final primaryFocus = FocusManager.instance.primaryFocus;
    if (primaryFocus != null && primaryFocus != _keyboardFocusNode) {
      // Allow typing inside TextFields without firing single-key shortcuts.
      final ctx = primaryFocus.context;
      if (ctx != null &&
          ctx.findAncestorWidgetOfExactType<EditableText>() != null) {
        return KeyEventResult.ignored;
      }
    }

    final kb = HardwareKeyboard.instance;
    final ctrlOrCmd = kb.isControlPressed || kb.isMetaPressed;
    final shift = kb.isShiftPressed;
    final key = event.logicalKey;
    final notifier = ref.read(editStateProvider.notifier);

    if (ctrlOrCmd && key == LogicalKeyboardKey.keyO) {
      _openFiles();
      return KeyEventResult.handled;
    }
    if (ctrlOrCmd && key == LogicalKeyboardKey.keyS) {
      _openExportDialog();
      return KeyEventResult.handled;
    }
    if (shift && key == LogicalKeyboardKey.keyE) {
      _openExportDialog();
      return KeyEventResult.handled;
    }
    if (ctrlOrCmd && key == LogicalKeyboardKey.keyZ) {
      if (shift) {
        notifier.redo();
      } else {
        notifier.undo();
      }
      return KeyEventResult.handled;
    }
    if (ctrlOrCmd && key == LogicalKeyboardKey.keyY) {
      notifier.redo();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyG && !ctrlOrCmd) {
      notifier.toggleGrid();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyB && !ctrlOrCmd) {
      notifier.toggleBlackAndWhite();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyR && !ctrlOrCmd) {
      notifier.rotateBy90(clockwise: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyF && !ctrlOrCmd) {
      _viewportController.fitToScreen();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _isFullscreen) {
      setState(() => _isFullscreen = false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _showMobileSheet(BuildContext context, {required String title, required Widget child}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.58,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(editStateProvider);
    final edit = history.current;
    final loaded = ref.watch(loadedImageProvider);
    final notifier = ref.read(editStateProvider.notifier);
    final lockCropAspect = ref.watch(cropAspectLockProvider);
    final lockCropNotifier = ref.read(cropAspectLockProvider.notifier);

    ref.listen<LoadedImageState>(loadedImageProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage &&
          mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
        ref.read(loadedImageProvider.notifier).clearError();
      }
    });

    final isWide =
        MediaQuery.sizeOf(context).width >= AppConstants.desktopBreakpoint;
    final hasImage = loaded.bundle != null && edit.hasImage;

    final canvasBody = DropTarget(
      onDragEntered: (_) => setState(() => _isDraggingOver = true),
      onDragExited: (_) => setState(() => _isDraggingOver = false),
      onDragDone: _handleDrop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!hasImage)
            EmptyWorkspace(
              onOpenGallery: _openGallery,
              onOpenFiles: _openFiles,
              isDraggingOver: _isDraggingOver,
              recentFiles: ref.watch(recentFilesProvider),
              onOpenRecent: _openRecent,
              onRemoveRecent: _confirmRemoveRecent,
              onOpenFavorites: _openFavorites,
            )
          else
            CanvasViewport(
              previewImage: loaded.bundle!.previewImage,
              editState: edit,
              isCropMode: _isCropMode,
              lockCropAspectRatio: lockCropAspect,
              isSpacePressed: _isSpacePressed,
              isFullscreen: _isFullscreen,
              controller: _viewportController,
              onSingleTap: () =>
                  setState(() => _isFullscreen = !_isFullscreen),
              onCropChanged: (rect) =>
                  notifier.setCropRect(rect, recordHistory: false),
              onCropChangeEnd: (rect) =>
                  notifier.setCropRect(rect, recordHistory: true),
            ),
          if (loaded.isLoading)
            const ColoredBox(
              color: Color(0x55000000),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 14),
                        Text('Reading image header & texture...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            top: _isCropMode && hasImage ? 12 : -60,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !(_isCropMode && hasImage),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                opacity: _isCropMode && hasImage ? 1.0 : 0.0,
                child: Center(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      FilterChip(
                        avatar: Icon(
                          lockCropAspect
                              ? Icons.lock_outline_rounded
                              : Icons.lock_open_rounded,
                          size: 16,
                        ),
                        label: const Text('Keep Ratio'),
                        selected: lockCropAspect,
                        onSelected: lockCropNotifier.setLocked,
                      ),
                      if (!edit.cropRect.isFull)
                        FilledButton.tonalIcon(
                          onPressed: notifier.resetCrop,
                          icon: const Icon(Icons.crop_free_rounded, size: 18),
                          label: const Text('Reset'),
                        ),
                      FilledButton.icon(
                        onPressed: () => setState(() => _isCropMode = false),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Done Cropping'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: _isFullscreen
            ? null
            : AppBar(
                leading: hasImage
                    ? IconButton(
                        tooltip: 'Close photo',
                        onPressed: _closeImage,
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                title: Text(
                  edit.sourceMetadata?.fileName ?? AppConstants.appName,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  if (kIsWeb)
                    IconButton(
                      tooltip: 'Open image (Ctrl+O)',
                      onPressed: _openGallery,
                      icon: const Icon(Icons.folder_open_rounded),
                    )
                  else
                    PopupMenuButton<String>(
                      tooltip: 'Open image (Ctrl+O)',
                      icon: const Icon(Icons.folder_open_rounded),
                      onSelected: (value) {
                        if (value == 'open') {
                          _openGallery();
                        } else if (value == 'browse') {
                          _openFiles();
                        } else if (value == 'favorites') {
                          _openFavorites();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'open',
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              FileAccessService.isDesktop
                                  ? Icons.folder_open_rounded
                                  : Icons.photo_library_outlined,
                            ),
                            title: Text(
                              FileAccessService.isDesktop
                                  ? 'Open Image'
                                  : 'Photo Picker',
                            ),
                          ),
                        ),
                        if (FileAccessService.isMobile)
                          const PopupMenuItem(
                            value: 'browse',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.folder_open_rounded),
                              title: Text('Browse Files'),
                            ),
                          ),
                        const PopupMenuItem(
                          value: 'favorites',
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.favorite_outline_rounded),
                            title: Text('Favourites'),
                          ),
                        ),
                      ],
                    ),
                  if (hasImage && !kIsWeb) ...[
                    Builder(
                      builder: (context) {
                        final isFav = ref
                            .watch(favoritesProvider)
                            .any((e) => e.path == loaded.bundle!.sourcePath);
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        final pastelHeart = isDark
                            ? const Color(0xFFF2A6B3)
                            : const Color(0xFFE07A8D);
                        return IconButton(
                          tooltip: isFav
                              ? 'Remove from favourites'
                              : 'Add to favourites',
                          onPressed: _toggleCurrentFavorite,
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? pastelHeart : null,
                          ),
                        );
                      },
                    ),
                  ],
                  IconButton(
                    tooltip: 'Undo (Ctrl+Z)',
                    onPressed: history.canUndo ? notifier.undo : null,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: 'Redo (Ctrl+Shift+Z)',
                    onPressed: history.canRedo ? notifier.redo : null,
                    icon: const Icon(Icons.redo_rounded),
                  ),
                  if (isWide)
                    IconButton(
                      tooltip: 'Toggle grid (G)',
                      onPressed: hasImage ? notifier.toggleGrid : null,
                      icon: Icon(
                        edit.gridConfig.enabled
                            ? Icons.grid_on_rounded
                            : Icons.grid_off_rounded,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Black & White preview (B)',
                    onPressed:
                        hasImage ? notifier.toggleBlackAndWhite : null,
                    isSelected: edit.isBlackAndWhite,
                    selectedIcon: const Icon(Icons.contrast_rounded),
                    icon: const Icon(Icons.filter_b_and_w_rounded),
                  ),
                  IconButton(
                    tooltip: edit.keepScreenAwake
                        ? 'Screen wake lock ON'
                        : 'Keep screen awake',
                    onPressed: notifier.toggleKeepScreenAwake,
                    isSelected: edit.keepScreenAwake,
                    selectedIcon: const Icon(Icons.light_mode_rounded),
                    icon: const Icon(Icons.wb_sunny_outlined),
                  ),
                  if (isWide) ...[
                    IconButton(
                      tooltip: 'Fit to screen (F)',
                      onPressed:
                          hasImage ? _viewportController.fitToScreen : null,
                      icon: const Icon(Icons.fit_screen_rounded),
                    ),
                    IconButton(
                      tooltip: 'Fullscreen studio mode',
                      onPressed: hasImage
                          ? () => setState(() => _isFullscreen = true)
                          : null,
                      icon: const Icon(Icons.fullscreen_rounded),
                    ),
                    IconButton(
                      tooltip: _isInspectorVisible
                          ? 'Hide inspector'
                          : 'Show inspector',
                      onPressed: () => setState(
                        () => _isInspectorVisible = !_isInspectorVisible,
                      ),
                      icon: Icon(
                        _isInspectorVisible
                            ? Icons.view_sidebar_rounded
                            : Icons.view_sidebar_outlined,
                      ),
                    ),
                  ],
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () => SettingsDialog.show(context),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8, left: 4),
                    child: isWide
                        ? FilledButton.icon(
                            onPressed: hasImage ? _openExportDialog : null,
                            icon: const Icon(Icons.save_alt_rounded, size: 18),
                            label: const Text('Export'),
                          )
                        : IconButton(
                            tooltip: 'Export lossless',
                            onPressed: hasImage ? _openExportDialog : null,
                            icon: const Icon(Icons.save_alt_rounded),
                          ),
                  ),
                ],
              ),
        body: Row(
          children: [
            Expanded(child: canvasBody),
            if (isWide)
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: (_isInspectorVisible && !_isFullscreen)
                    ? AppConstants.inspectorWidth
                    : 0,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: AppConstants.inspectorWidth,
                    maxWidth: AppConstants.inspectorWidth,
                    child: InspectorPanel(
                      isCropMode: _isCropMode,
                      onToggleCropMode: () =>
                          setState(() => _isCropMode = !_isCropMode),
                    ),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: (!isWide && !_isFullscreen)
            ? _MobileBottomToolbar(
                hasImage: hasImage,
                gridEnabled: edit.gridConfig.enabled,
                onOpenGrid: () => _showMobileSheet(
                  context,
                  title: 'Grid & Sub-Grid',
                  child: const GridControls(),
                ),
                onOpenCrop: () => _showMobileSheet(
                  context,
                  title: 'Crop & Rotate',
                  child: CropRotateControls(
                    isCropMode: _isCropMode,
                    onToggleCropMode: () {
                      setState(() => _isCropMode = !_isCropMode);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                onOpenPaper: () => _showMobileSheet(
                  context,
                  title: 'Paper Size & DPI',
                  child: const PaperSizeControls(),
                ),
                onFit: _viewportController.fitToScreen,
                onToggleGrid: notifier.toggleGrid,
              )
            : null,
      ),
    );
  }
}

class _MobileBottomToolbar extends StatelessWidget {
  const _MobileBottomToolbar({
    required this.hasImage,
    required this.gridEnabled,
    required this.onOpenGrid,
    required this.onOpenCrop,
    required this.onOpenPaper,
    required this.onFit,
    required this.onToggleGrid,
  });

  final bool hasImage;
  final bool gridEnabled;
  final VoidCallback onOpenGrid;
  final VoidCallback onOpenCrop;
  final VoidCallback onOpenPaper;
  final VoidCallback onFit;
  final VoidCallback onToggleGrid;

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ToolbarButton(
            icon: Icons.grid_on_rounded,
            label: 'Grid',
            onPressed: onOpenGrid,
          ),
          _ToolbarButton(
            icon: Icons.crop_rotate_rounded,
            label: 'Crop',
            onPressed: hasImage ? onOpenCrop : null,
          ),
          _ToolbarButton(
            icon: Icons.aspect_ratio_rounded,
            label: 'Paper',
            onPressed: onOpenPaper,
          ),
          _ToolbarButton(
            icon: gridEnabled
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            label: gridEnabled ? 'Hide' : 'Show',
            onPressed: hasImage ? onToggleGrid : null,
          ),
          _ToolbarButton(
            icon: Icons.fit_screen_rounded,
            label: 'Fit',
            onPressed: hasImage ? onFit : null,
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = enabled
        ? Theme.of(context).colorScheme.onSurface
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38);

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppConstants.minTouchTargetSize,
          minHeight: AppConstants.minTouchTargetSize,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
