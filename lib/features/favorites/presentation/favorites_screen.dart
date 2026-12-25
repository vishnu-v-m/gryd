import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/utils/platform_file_io.dart';
import 'package:gryd/features/favorites/application/favorites_notifier.dart';
import 'package:gryd/features/favorites/domain/favorite_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Material 3 Favourites browser supporting List/Grid toggle,
/// cached thumbnails, missing-file prompts, and multi-select management.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({
    super.key,
    this.initialManageMode = false,
  });

  final bool initialManageMode;

  /// Opens the Favourites picker and returns the selected file path (if any).
  static Future<String?> pickFavorite(BuildContext context) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const FavoritesScreen(initialManageMode: false),
      ),
    );
  }

  /// Opens the Favourites manager directly in multi-select mode.
  static Future<void> openManager(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const FavoritesScreen(initialManageMode: true),
      ),
    );
  }

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  bool _isGridView = true;
  late bool _isSelectMode;
  final Set<String> _selectedPaths = <String>{};

  @override
  void initState() {
    super.initState();
    _isSelectMode = widget.initialManageMode;
  }

  void _toggleSelection(String path) {
    setState(() {
      if (_selectedPaths.contains(path)) {
        _selectedPaths.remove(path);
      } else {
        _selectedPaths.add(path);
      }
    });
  }

  void _toggleSelectAll(List<FavoriteEntry> items) {
    setState(() {
      if (_selectedPaths.length == items.length) {
        _selectedPaths.clear();
      } else {
        _selectedPaths
          ..clear()
          ..addAll(items.map((e) => e.path));
      }
    });
  }

  Future<void> _removeSelected() async {
    if (_selectedPaths.isEmpty) return;
    final count = _selectedPaths.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove from favourites?'),
        content: Text(
          count == 1
              ? 'Remove 1 selected photo from your favourites?'
              : 'Remove $count selected photos from your favourites?',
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
    if (confirmed != true || !mounted) return;

    final toRemove = Set<String>.from(_selectedPaths);
    await ref.read(favoritesProvider.notifier).removeMany(toRemove);
    if (!mounted) return;
    setState(() {
      _selectedPaths.clear();
      if (!widget.initialManageMode) {
        _isSelectMode = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count == 1
              ? 'Removed 1 item from favourites.'
              : 'Removed $count items from favourites.',
        ),
      ),
    );
  }

  Future<void> _onTapEntry(FavoriteEntry entry) async {
    if (_isSelectMode) {
      _toggleSelection(entry.path);
      return;
    }

    final exists = await PlatformFileIo.exists(entry.path);
    if (!mounted) return;
    if (exists) {
      Navigator.of(context).pop(entry.path);
      return;
    }

    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('File not found'),
        content: Text(
          '"${entry.fileName}" could not be found on disk. Would you like to keep this entry or remove it from Favourites?',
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
      await ref.read(favoritesProvider.notifier).removeByPath(entry.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    final scheme = Theme.of(context).colorScheme;
    final allSelected =
        favorites.isNotEmpty && _selectedPaths.length == favorites.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectMode && _selectedPaths.isNotEmpty
              ? '${_selectedPaths.length} selected'
              : widget.initialManageMode
                  ? 'Manage Favourites'
                  : 'Favourites',
        ),
        actions: [
          if (favorites.isNotEmpty && _isSelectMode) ...[
            IconButton(
              tooltip: allSelected ? 'Deselect all' : 'Select all',
              onPressed: () => _toggleSelectAll(favorites),
              icon: Icon(
                allSelected
                    ? Icons.deselect_rounded
                    : Icons.select_all_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Remove selected',
              onPressed: _selectedPaths.isEmpty ? null : _removeSelected,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ] else if (favorites.isNotEmpty) ...[
            IconButton(
              tooltip: 'Select multiple',
              onPressed: () => setState(() => _isSelectMode = true),
              icon: const Icon(Icons.checklist_rounded),
            ),
          ],
          IconButton(
            tooltip: _isGridView ? 'Switch to list view' : 'Switch to grid view',
            onPressed: () => setState(() => _isGridView = !_isGridView),
            icon: Icon(
              _isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      body: favorites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 56,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No favourites yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the heart icon in the top toolbar while editing a photo to save it here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            )
          : _isGridView
              ? GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final entry = favorites[index];
                    final selected = _selectedPaths.contains(entry.path);
                    return _FavoriteGridCard(
                      entry: entry,
                      isSelectMode: _isSelectMode,
                      isSelected: selected,
                      onTap: () => _onTapEntry(entry),
                      onLongPress: () {
                        setState(() {
                          _isSelectMode = true;
                          _selectedPaths.add(entry.path);
                        });
                      },
                    );
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final entry = favorites[index];
                    final selected = _selectedPaths.contains(entry.path);
                    return _FavoriteListTile(
                      entry: entry,
                      isSelectMode: _isSelectMode,
                      isSelected: selected,
                      onTap: () => _onTapEntry(entry),
                      onLongPress: () {
                        setState(() {
                          _isSelectMode = true;
                          _selectedPaths.add(entry.path);
                        });
                      },
                    );
                  },
                ),
    );
  }
}

class _FavoriteGridCard extends StatelessWidget {
  const _FavoriteGridCard({
    required this.entry,
    required this.isSelectMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final FavoriteEntry entry;
  final bool isSelectMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: isSelected
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? scheme.primary : scheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _CachedThumbnail(thumbnailPath: entry.thumbnailPath),
                  if (isSelectMode)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: isSelected
                            ? scheme.primary
                            : scheme.surface.withValues(alpha: 0.85),
                        child: Icon(
                          isSelected
                              ? Icons.check_rounded
                              : Icons.circle_outlined,
                          size: 16,
                          color: isSelected
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (entry.width != null && entry.height != null)
                    Text(
                      '${entry.width} × ${entry.height}'
                      '${entry.format != null ? ' · ${entry.format}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteListTile extends StatelessWidget {
  const _FavoriteListTile({
    required this.entry,
    required this.isSelectMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final FavoriteEntry entry;
  final bool isSelectMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  String get _subtitle {
    final parts = <String>[];
    if (entry.width != null && entry.height != null) {
      parts.add('${entry.width} × ${entry.height}');
    }
    if (entry.format != null && entry.format!.isNotEmpty) {
      parts.add(entry.format!);
    }
    final isTempCachePath = entry.path.contains('/cache/') ||
        entry.path.contains('\\cache\\') ||
        entry.path.contains('/tmp/');
    if (!isTempCachePath) {
      parts.add(entry.path);
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: isSelected
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? scheme.primary : scheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: _CachedThumbnail(thumbnailPath: entry.thumbnailPath),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isSelectMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => onTap(),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CachedThumbnail extends StatefulWidget {
  const _CachedThumbnail({required this.thumbnailPath});

  final String? thumbnailPath;

  @override
  State<_CachedThumbnail> createState() => _CachedThumbnailState();
}

class _CachedThumbnailState extends State<_CachedThumbnail> {
  Future<Uint8List?>? _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = PlatformFileIo.readThumbnail(widget.thumbnailPath);
  }

  @override
  void didUpdateWidget(covariant _CachedThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thumbnailPath != widget.thumbnailPath) {
      _bytesFuture = PlatformFileIo.readThumbnail(widget.thumbnailPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: FutureBuilder<Uint8List?>(
        future: _bytesFuture,
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes != null && bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Icon(
                Icons.broken_image_outlined,
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          return Icon(
            Icons.image_outlined,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          );
        },
      ),
    );
  }
}
