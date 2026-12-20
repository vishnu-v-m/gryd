import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Offline-first Material 3 About dialog displaying app metadata, author info,
/// GitHub profile, repository details (with one-tap copy), and OSS licenses.
class AppAboutDialog extends StatelessWidget {
  const AppAboutDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const AppAboutDialog(),
    );
  }

  Future<void> _copyToClipboard(
    BuildContext context, {
    required String label,
    required String value,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.grid_on_rounded,
              color: scheme.onPrimaryContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppConstants.appName,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppConstants.repositoryDescription,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _InfoCard(
                icon: Icons.person_outline_rounded,
                title: 'Developer',
                subtitle:
                    '${AppConstants.authorName} (${AppConstants.githubHandle})',
              ),
              const SizedBox(height: 10),
              _CopyableLinkCard(
                icon: Icons.account_circle_outlined,
                title: 'GitHub Profile',
                url: AppConstants.githubProfileUrl,
                onCopy: () => _copyToClipboard(
                  context,
                  label: 'GitHub profile URL',
                  value: AppConstants.githubProfileUrl,
                ),
              ),
              const SizedBox(height: 10),
              _CopyableLinkCard(
                icon: Icons.code_rounded,
                title: 'Repository · ${AppConstants.repositoryName}',
                url: AppConstants.githubRepoUrl,
                onCopy: () => _copyToClipboard(
                  context,
                  label: 'Repository URL',
                  value: AppConstants.githubRepoUrl,
                ),
              ),
              const SizedBox(height: 10),
              _CopyableLinkCard(
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug / Issues',
                url: AppConstants.githubIssuesUrl,
                onCopy: () => _copyToClipboard(
                  context,
                  label: 'GitHub Issues URL',
                  value: AppConstants.githubIssuesUrl,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            kIsWeb
                                ? 'In-Browser Processing & GitHub Pages'
                                : 'Privacy-First & 100% Offline',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kIsWeb
                          ? 'Images are processed locally in your browser with no ads or app analytics. Since this web app is hosted on GitHub Pages, hosting follows GitHub\'s privacy policies. For a 100% offline experience, download the desktop or mobile app from the releases page: ${AppConstants.githubReleasesUrl}'
                          : 'Zero data collection, zero ads, and no network access. Links are copyable so the app never makes outbound connections.',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (kIsWeb) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                const ClipboardData(
                                  text: AppConstants.githubReleasesUrl,
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Releases link copied'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.download_outlined, size: 16),
                            label: const Text('Copy Releases Link'),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                const ClipboardData(
                                  text: AppConstants.githubPrivacyPolicyUrl,
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('GitHub Privacy Policy link copied'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.policy_outlined, size: 16),
                            label: const Text('Copy GitHub Privacy Link'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: const [
                  _TechChip(label: 'Flutter'),
                  _TechChip(label: 'Impeller'),
                  _TechChip(label: 'Material 3'),
                  _TechChip(label: 'Android · iOS · Windows · Linux · macOS'),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            showLicensePage(
              context: context,
              applicationName: AppConstants.appName,
              applicationVersion: AppConstants.appVersion,
              applicationLegalese: '© ${AppConstants.authorName}',
            );
          },
          icon: const Icon(Icons.description_outlined, size: 18),
          label: const Text('Licenses'),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableLinkCard extends StatelessWidget {
  const _CopyableLinkCard({
    required this.icon,
    required this.title,
    required this.url,
    required this.onCopy,
  });

  final IconData icon;
  final String title;
  final String url;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                SelectableText(
                  url,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy URL',
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

class _TechChip extends StatelessWidget {
  const _TechChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
