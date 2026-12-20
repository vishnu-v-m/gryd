import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/constants/paper_presets.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/core/utils/file_access_service.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:material_ui/material_ui.dart';

/// Controls for selecting ISO/US paper presets, custom dimensions, DPI,
/// Portrait/Landscape orientation swap, and Fit mode (Contain/Cover/Stretch).
class PaperSizeControls extends ConsumerStatefulWidget {
  const PaperSizeControls({super.key});

  @override
  ConsumerState<PaperSizeControls> createState() => _PaperSizeControlsState();
}

class _PaperSizeControlsState extends ConsumerState<PaperSizeControls> {
  late final TextEditingController _widthCtrl;
  late final TextEditingController _heightCtrl;

  @override
  void initState() {
    super.initState();
    final paper = ref.read(editStateProvider).current.targetPaperSize;
    _widthCtrl = TextEditingController(text: _formatNumber(paper.customWidth));
    _heightCtrl = TextEditingController(text: _formatNumber(paper.customHeight));
  }

  @override
  void dispose() {
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  String _formatNumber(double val) =>
      val % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(1);

  void _applyCustomSize(PaperSizeConfig current) {
    final w = double.tryParse(_widthCtrl.text.trim());
    final h = double.tryParse(_heightCtrl.text.trim());
    if (w == null || h == null || w <= 0 || h <= 0) return;
    ref.read(editStateProvider.notifier).setPaperSize(
          current.copyWith(customWidth: w, customHeight: h),
        );
  }

  @override
  Widget build(BuildContext context) {
    final edit = ref.watch(editStateProvider).current;
    final paper = edit.targetPaperSize;
    final notifier = ref.read(editStateProvider.notifier);
    final outSize = edit.outputPixelSize;
    final mp = CoordinateMath.megapixels(outSize.width, outSize.height);
    final ramMb = CoordinateMath.estimateRgbaMemoryMb(
      outSize.width,
      outSize.height,
    );
    final scheme = Theme.of(context).colorScheme;
    final threshold = FileAccessService.isDesktop
        ? AppConstants.desktopExtremeExportMpThreshold
        : AppConstants.mobileExtremeExportMpThreshold;
    final isExtreme = edit.hasImage && mp > threshold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Paper Size Preset',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Original'),
              selected: paper.isOriginal,
              onSelected: (_) => notifier.setPaperSize(
                paper.copyWith(presetId: PaperPresets.originalId),
              ),
            ),
            for (final preset in PaperPresets.all)
              ChoiceChip(
                label: Text(preset.name),
                selected: paper.presetId == preset.id,
                onSelected: (_) => notifier.setPaperSize(
                  paper.copyWith(presetId: preset.id),
                ),
              ),
            ChoiceChip(
              label: const Text('Custom'),
              selected: paper.isCustom,
              onSelected: (_) => notifier.setPaperSize(
                paper.copyWith(presetId: PaperPresets.customId),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !paper.isOriginal
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Portrait'),
                      icon: Icon(Icons.crop_portrait_rounded, size: 18),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Landscape'),
                      icon: Icon(Icons.crop_landscape_rounded, size: 18),
                    ),
                  ],
                  selected: {paper.isLandscape},
                  onSelectionChanged: (sel) => notifier.setPaperSize(
                    paper.copyWith(isLandscape: sel.first),
                  ),
                ),
              ),
            ],
          ),
          if (paper.isCustom) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _widthCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Width (${paper.unit.symbol})',
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _applyCustomSize(paper),
                    onEditingComplete: () => _applyCustomSize(paper),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _heightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Height (${paper.unit.symbol})',
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _applyCustomSize(paper),
                    onEditingComplete: () => _applyCustomSize(paper),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<MeasurementUnit>(
              showSelectedIcon: false,
              segments: [
                for (final u in MeasurementUnit.values)
                  ButtonSegment(value: u, label: Text(u.symbol)),
              ],
              selected: {paper.unit},
              onSelectionChanged: (sel) {
                notifier.setPaperSize(paper.copyWith(unit: sel.first));
              },
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => _applyCustomSize(paper),
              child: const Text('Apply Custom Size'),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Print DPI',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final dpi in PaperPresets.commonDpiOptions)
                ButtonSegment(value: dpi, label: Text('$dpi')),
            ],
            selected: {
              PaperPresets.commonDpiOptions.contains(paper.dpi)
                  ? paper.dpi
                  : 300,
            },
            onSelectionChanged: (sel) => notifier.setPaperSize(
              paper.copyWith(dpi: sel.first),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Fit Mode',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          SegmentedButton<FitMode>(
            showSelectedIcon: false,
            segments: [
              for (final mode in FitMode.values)
                ButtonSegment(value: mode, label: Text(mode.label)),
            ],
            selected: {paper.fitMode},
            onSelectionChanged: (sel) => notifier.setPaperSize(
              paper.copyWith(fitMode: sel.first),
            ),
          ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        if (edit.hasImage) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isExtreme
                  ? scheme.errorContainer.withValues(alpha: 0.65)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Output: ${outSize.width} × ${outSize.height} px (${mp.toStringAsFixed(1)} MP)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isExtreme
                            ? scheme.onErrorContainer
                            : scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Est. uncompressed RGBA: ${ramMb.toStringAsFixed(0)} MB',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isExtreme
                            ? scheme.onErrorContainer
                            : scheme.onSurfaceVariant,
                      ),
                ),
                if (isExtreme) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'High-memory export. Consider 150 DPI on low-RAM mobile devices.',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
