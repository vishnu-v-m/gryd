import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/theme/app_theme.dart';
import 'package:gryd/core/utils/file_access_service.dart';
import 'package:gryd/features/recent_files/domain/recent_file_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Studio empty-state prompt inviting artists to open or drop a reference image.
class EmptyWorkspace extends StatelessWidget {
  const EmptyWorkspace({
    super.key,
    required this.onOpenGallery,
    required this.onOpenFiles,
    this.isDraggingOver = false,
    this.recentFiles = const [],
    this.onOpenRecent,
    this.onRemoveRecent,
    this.onOpenFavorites,
  });

  final VoidCallback onOpenGallery;
  final VoidCallback onOpenFiles;
  final bool isDraggingOver;
  final List<RecentFileEntry> recentFiles;
  final ValueChanged<RecentFileEntry>? onOpenRecent;
  final ValueChanged<RecentFileEntry>? onRemoveRecent;
  final VoidCallback? onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final studio = context.studioColors;
    final textTheme = Theme.of(context).textTheme;
    final isDesktop = FileAccessService.isDesktop;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          decoration: BoxDecoration(
            color: isDraggingOver
                ? scheme.primaryContainer.withValues(alpha: 0.35)
                : scheme.surfaceContainerLow.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDraggingOver ? scheme.primary : studio.panelBorder,
              width: isDraggingOver ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isDraggingOver ? Icons.file_download : Icons.grid_on_rounded,
                  size: 36,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isDraggingOver
                    ? 'Drop reference image here'
                    : AppConstants.appName,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                kIsWeb
                    ? 'Drag and drop a JPEG, PNG, WebP, or BMP image onto the canvas, or browse from disk. Processing stays in your browser; hosted on GitHub Pages under GitHub\'s privacy policies.'
                    : isDesktop
                        ? 'Drag and drop a JPEG, PNG, WebP, or BMP image onto the canvas, or browse from disk. Everything stays 100% offline.'
                        : 'Open a photo or raw image file to overlay precision sketch grids. Zero ads, zero data collection, 100% offline.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: onOpenGallery,
                    icon: Icon(
                      isDesktop || kIsWeb
                          ? Icons.folder_open_rounded
                          : Icons.photo_library_outlined,
                    ),
                    label: Text(isDesktop || kIsWeb ? 'Open Image' : 'Photo Picker'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(148, 48),
                    ),
                  ),
                  if (!isDesktop && !kIsWeb)
                    OutlinedButton.icon(
                      onPressed: onOpenFiles,
                      icon: const Icon(Icons.folder_open_rounded),
                      label: const Text('Browse Files'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(148, 48),
                      ),
                    ),
                  if (!kIsWeb && onOpenFavorites != null)
                    OutlinedButton.icon(
                      onPressed: onOpenFavorites,
                      icon: const Icon(Icons.favorite_outline_rounded),
                      label: const Text('Favourites'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(148, 48),
                      ),
                    ),
                ],
              ),
              if (kIsWeb) ...[
                const SizedBox(height: 16),
                Text(
                  'Want 100% offline use? Download Gryd from the releases page:',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      const ClipboardData(
                        text: AppConstants.githubReleasesUrl,
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Releases link copied: ${AppConstants.githubReleasesUrl}'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.download_outlined, size: 16),
                  label: const Text('Copy Releases Link'),
                ),
              ],
              if (isDesktop) ...[
                const SizedBox(height: 20),
                Text(
                  'Shortcuts: Ctrl+O Open · G Grid · B B&W · R Rotate · F Fit · Ctrl+S Export',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (!kIsWeb && recentFiles.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Recent',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Hold item to remove',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final entry in recentFiles)
                  _RecentFileTile(
                    entry: entry,
                    onTap: () => onOpenRecent?.call(entry),
                    onLongPress: () => onRemoveRecent?.call(entry),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentFileTile extends StatelessWidget {
  const _RecentFileTile({
    required this.entry,
    required this.onTap,
    required this.onLongPress,
  });

  final RecentFileEntry entry;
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
    return parts.isEmpty ? entry.path : '${parts.join(' · ')} · ${entry.path}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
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
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
