import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/features/favorites/application/favorites_notifier.dart';
import 'package:gryd/features/favorites/presentation/favorites_screen.dart';
import 'package:gryd/features/recent_files/application/recent_files_notifier.dart';
import 'package:gryd/features/settings/application/settings_notifier.dart';
import 'package:gryd/features/settings/domain/app_settings.dart';
import 'package:gryd/features/settings/presentation/about_dialog.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Settings dialog covering Theme (System/Light/Dark/AMOLED),
/// Dynamic Color, Wake Lock defaults, Grid defaults, and Privacy guarantee.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final recentFiles = ref.watch(recentFilesProvider);
    final favorites = ref.watch(favoritesProvider);
    final currentGrid = ref.watch(editStateProvider).current.gridConfig;
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.settings_outlined),
          SizedBox(width: 10),
          Text('Settings'),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in AppThemeMode.values)
                    ChoiceChip(
                      label: Text(mode.label),
                      selected: settings.themeMode == mode,
                      onSelected: (_) => notifier.setThemeMode(mode),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dynamic Color'),
                subtitle: const Text('Use OS wallpaper palette (Android 12+ / Desktop)'),
                value: settings.useDynamicColor,
                onChanged: notifier.setUseDynamicColor,
              ),
              const Divider(height: 20),
              Text(
                'Studio Defaults',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Keep Screen Awake by Default'),
                subtitle: const Text('Prevents screen timeout while sketching'),
                value: settings.defaultKeepScreenAwake,
                onChanged: notifier.setDefaultKeepScreenAwake,
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () {
                  notifier.setDefaultGridConfig(currentGrid);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Saved current grid settings as default.'),
                    ),
                  );
                },
                icon: const Icon(Icons.bookmark_border_rounded, size: 18),
                label: const Text('Save Current Grid as Default'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: recentFiles.isEmpty
                    ? null
                    : () {
                        ref.read(recentFilesProvider.notifier).clearAll();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cleared recent files history.'),
                          ),
                        );
                      },
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: Text(
                  recentFiles.isEmpty
                      ? 'Clear Recent Files'
                      : 'Clear Recent Files (${recentFiles.length})',
                ),
              ),
              if (!kIsWeb) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => FavoritesScreen.openManager(context),
                  icon: const Icon(Icons.favorite_outline_rounded, size: 18),
                  label: Text(
                    favorites.isEmpty
                        ? 'Manage Favourites'
                        : 'Manage Favourites (${favorites.length})',
                  ),
                ),
              ],
              const Divider(height: 24),
              Text(
                'About',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(
                  Icons.info_outline_rounded,
                  color: scheme.primary,
                ),
                title: const Text('${AppConstants.appName} v${AppConstants.appVersion}'),
                subtitle: const Text(
                  '${AppConstants.authorName} · ${AppConstants.repositoryName}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppAboutDialog.show(context),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '100% Offline · Zero Ads · Zero Data Collection\nAll processing happens strictly on your device.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
