import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/core/utils/file_access_service.dart';
import 'package:gryd/features/export/application/export_notifier.dart';
import 'package:gryd/features/export/domain/export_config.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Export dialog running full-resolution background isolate export
/// with format picker, extreme-memory guardrail, progress reporting & cancel.
class ExportDialog extends ConsumerStatefulWidget {
  const ExportDialog({
    super.key,
    required this.referenceViewportSize,
  });

  final double referenceViewportSize;

  static Future<void> show(
    BuildContext context, {
    required double referenceViewportSize,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ExportDialog(
        referenceViewportSize: referenceViewportSize,
      ),
    );
  }

  @override
  ConsumerState<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends ConsumerState<ExportDialog> {
  ExportConfig _config = ExportConfig(
    saveToGallery: FileAccessService.isMobile,
  );

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final current = ref.read(exportProvider);
      if (!current.isRunning) {
        ref.read(exportProvider.notifier).reset();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final edit = ref.watch(editStateProvider).current;
    final progress = ref.watch(exportProvider);
    final exportNotifier = ref.read(exportProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    final out = edit.outputPixelSize;
    final mp = CoordinateMath.megapixels(out.width, out.height);
    final ramMb = CoordinateMath.estimateRgbaMemoryMb(out.width, out.height);
    final threshold = FileAccessService.isDesktop
        ? AppConstants.desktopExtremeExportMpThreshold
        : AppConstants.mobileExtremeExportMpThreshold;
    final isExtreme = mp > threshold;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.save_alt_rounded),
          SizedBox(width: 10),
          Text('Lossless Export'),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Output summary badge.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${out.width} × ${out.height} px  (${mp.toStringAsFixed(1)} MP)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Preset: ${edit.targetPaperSize.displayName} · Processed from original file',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              if (isExtreme) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Large export (~${ramMb.toStringAsFixed(0)} MB raw RGBA). On low-RAM mobile devices, consider lowering DPI to 150.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onErrorContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (!progress.isRunning &&
                  progress.stage != ExportStage.completed) ...[
                Text(
                  'Format',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                RadioGroup<ExportFormat>(
                  groupValue: _config.format,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _config = _config.copyWith(format: value));
                    }
                  },
                  child: Column(
                    children: [
                      for (final format in ExportFormat.values)
                        RadioListTile<ExportFormat>(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(format.label),
                          subtitle: Text(format.description),
                          value: format,
                        ),
                    ],
                  ),
                ),
                if (_config.format == ExportFormat.jpeg) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('JPEG Quality'),
                      Text(
                        '${_config.jpegQuality}%',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                  Slider(
                    value: _config.jpegQuality.toDouble(),
                    min: 80,
                    max: 100,
                    divisions: 20,
                    label: '${_config.jpegQuality}%',
                    onChanged: (v) => setState(
                      () => _config = _config.copyWith(jpegQuality: v.round()),
                    ),
                  ),
                ],
                const Divider(height: 20),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Include Grid Overlay'),
                  value: _config.includeGrid,
                  onChanged: (v) => setState(
                    () => _config = _config.copyWith(includeGrid: v ?? true),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Include Coordinate Labels'),
                  value: _config.includeLabels && _config.includeGrid,
                  onChanged: _config.includeGrid
                      ? (v) => setState(
                            () => _config =
                                _config.copyWith(includeLabels: v ?? true),
                          )
                      : null,
                ),
                if (FileAccessService.isMobile)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Save to Photos / Gallery'),
                    value: _config.saveToGallery,
                    onChanged: (v) => setState(
                      () =>
                          _config = _config.copyWith(saveToGallery: v ?? false),
                    ),
                  ),
              ] else ...[
                const SizedBox(height: 12),
                Text(
                  progress.stage.label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress.stage == ExportStage.completed
                      ? 1.0
                      : progress.fraction > 0
                          ? progress.fraction
                          : null,
                ),
                const SizedBox(height: 10),
                if (progress.stage == ExportStage.completed) ...[
                  Text(
                    progress.message ??
                        'Saved ${progress.outputWidth ?? out.width} × ${progress.outputHeight ?? out.height} px'
                            ' (${CoordinateMath.formatBytes(progress.outputBytes ?? 0)})',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (progress.outputPath != null) ...[
                    const SizedBox(height: 6),
                    SelectableText(
                      progress.outputPath!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ] else if (progress.message != null) ...[
                  Text(
                    progress.message!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
              if (progress.stage == ExportStage.failed &&
                  progress.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  progress.errorMessage!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (progress.isRunning)
          TextButton(
            onPressed: exportNotifier.cancel,
            child: const Text('Cancel'),
          )
        else ...[
          TextButton(
            onPressed: () {
              exportNotifier.reset();
              Navigator.of(context).pop();
            },
            child: Text(
              progress.stage == ExportStage.completed ? 'Done' : 'Close',
            ),
          ),
          if (progress.stage != ExportStage.completed)
            FilledButton.icon(
              onPressed: () => exportNotifier.runExport(
                editState: edit,
                config: _config,
                referenceViewportSize: widget.referenceViewportSize,
              ),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export'),
            ),
        ],
      ],
    );
  }
}
