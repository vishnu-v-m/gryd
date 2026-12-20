import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:material_ui/material_ui.dart';

/// Shared primary & precision sub-grid control surface used by both the
/// desktop right-hand inspector panel and mobile modal bottom sheets.
class GridControls extends ConsumerWidget {
  const GridControls({super.key});

  static const _animDuration = Duration(milliseconds: 220);

  Future<void> _pickCustomColor({
    required BuildContext context,
    required String title,
    required Color initialColor,
    required ValueChanged<Color> onPicked,
  }) async {
    var selected = initialColor;
    final confirmed = await ColorPicker(
      color: initialColor,
      onColorChanged: (c) => selected = c,
      enableOpacity: false,
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.both: false,
        ColorPickerType.primary: true,
        ColorPickerType.accent: false,
        ColorPickerType.wheel: true,
      },
      showColorCode: true,
      colorCodeHasColor: true,
      heading: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ).showPickerDialog(
      context,
      constraints: const BoxConstraints(
        minHeight: 420,
        minWidth: 300,
        maxWidth: 340,
      ),
    );
    if (confirmed) onPicked(selected);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(editStateProvider).current;
    final grid = edit.gridConfig;
    final notifier = ref.read(editStateProvider.notifier);
    final effectiveRows = edit.effectiveMajorCountY;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show Grid Overlay'),
          value: grid.enabled,
          onChanged: (v) => notifier.updateGridConfig(grid.copyWith(enabled: v)),
        ),
        const SizedBox(height: 6),
        SegmentedButton<GridDivisionMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: GridDivisionMode.squareCells,
              label: Text('Square Cells'),
            ),
            ButtonSegment(
              value: GridDivisionMode.rowsAndColumns,
              label: Text('Rows × Cols'),
            ),
          ],
          selected: {grid.divisionMode},
          onSelectionChanged: (sel) => notifier.updateGridConfig(
            grid.copyWith(divisionMode: sel.first),
          ),
        ),
        const SizedBox(height: 14),
        _SliderRow(
          label: 'Columns (X)',
          valueText: '${grid.majorCountX}',
          value: grid.majorCountX.toDouble(),
          min: 1,
          max: 40,
          divisions: 39,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(majorCountX: v.round()),
            recordHistory: false,
          ),
          onChangeEnd: (v) => notifier.updateGridConfig(
            grid.copyWith(majorCountX: v.round()),
            recordHistory: true,
          ),
        ),
        AnimatedSize(
          duration: _animDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: _animDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: grid.divisionMode == GridDivisionMode.rowsAndColumns
                ? KeyedSubtree(
                    key: const ValueKey('rows_slider'),
                    child: _SliderRow(
                      label: 'Rows (Y)',
                      valueText: '${grid.majorCountY}',
                      value: grid.majorCountY.toDouble(),
                      min: 1,
                      max: 40,
                      divisions: 39,
                      onChanged: (v) => notifier.updateGridConfig(
                        grid.copyWith(majorCountY: v.round()),
                        recordHistory: false,
                      ),
                      onChangeEnd: (v) => notifier.updateGridConfig(
                        grid.copyWith(majorCountY: v.round()),
                        recordHistory: true,
                      ),
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey('auto_rows'),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Auto rows for square cells: $effectiveRows',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ),
          ),
        ),
        const Divider(height: 24),
        Text(
          'Major Grid Color',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        _ColorSwatchRow(
          selectedColorValue: grid.majorColorValue,
          tooltipPrefix: 'Major',
          onSelect: (colorValue) => notifier.updateGridConfig(
            grid.copyWith(majorColorValue: colorValue),
          ),
          onPickCustom: () => _pickCustomColor(
            context: context,
            title: 'Custom Major Grid Color',
            initialColor: Color(grid.majorColorValue),
            onPicked: (c) => notifier.updateGridConfig(
              grid.copyWith(majorColorValue: c.toARGB32()),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _SliderRow(
          label: 'Major Thickness',
          valueText: '${grid.majorThickness.toStringAsFixed(1)} px',
          value: grid.majorThickness,
          min: 0.5,
          max: 6.0,
          divisions: 22,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(majorThickness: v),
            recordHistory: false,
          ),
          onChangeEnd: (v) => notifier.updateGridConfig(
            grid.copyWith(majorThickness: v),
            recordHistory: true,
          ),
        ),
        _SliderRow(
          label: 'Major Opacity',
          valueText: '${(grid.majorOpacity * 100).round()}%',
          value: grid.majorOpacity,
          min: 0.05,
          max: 1.0,
          divisions: 19,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(majorOpacity: v),
            recordHistory: false,
          ),
          onChangeEnd: (v) => notifier.updateGridConfig(
            grid.copyWith(majorOpacity: v),
            recordHistory: true,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Stroke Scaling Mode',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 6),
        SegmentedButton<GridStrokeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: GridStrokeMode.screenSpace,
              label: Text('Screen-Space'),
            ),
            ButtonSegment(
              value: GridStrokeMode.imageSpace,
              label: Text('Image-Space'),
            ),
          ],
          selected: {grid.strokeMode},
          onSelectionChanged: (sel) => notifier.updateGridConfig(
            grid.copyWith(strokeMode: sel.first),
          ),
        ),
        const Divider(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Precision Sub-Grid'),
          subtitle: Text(
            grid.subGridEnabled
                ? '${grid.subGridDivisions}×${grid.subGridDivisions} divisions per major cell'
                : 'Off',
          ),
          value: grid.subGridEnabled,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(subGridEnabled: v),
          ),
        ),
        AnimatedSize(
          duration: _animDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: grid.subGridEnabled
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 6),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 5, label: Text('5 × 5 Sub-Grid')),
                        ButtonSegment(value: 10, label: Text('10 × 10 Sub-Grid')),
                      ],
                      selected: {grid.subGridDivisions == 10 ? 10 : 5},
                      onSelectionChanged: (sel) => notifier.updateGridConfig(
                        grid.copyWith(subGridDivisions: sel.first),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Sub-Grid Color',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        if (grid.subColorValue != grid.majorColorValue)
                          TextButton(
                            onPressed: () => notifier.updateGridConfig(
                              grid.copyWith(subColorValue: grid.majorColorValue),
                            ),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: const Text('Match Major'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _ColorSwatchRow(
                      selectedColorValue: grid.subColorValue,
                      tooltipPrefix: 'Sub-grid',
                      onSelect: (colorValue) => notifier.updateGridConfig(
                        grid.copyWith(subColorValue: colorValue),
                      ),
                      onPickCustom: () => _pickCustomColor(
                        context: context,
                        title: 'Custom Sub-Grid Color',
                        initialColor: Color(grid.subColorValue),
                        onPicked: (c) => notifier.updateGridConfig(
                          grid.copyWith(subColorValue: c.toARGB32()),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SliderRow(
                      label: 'Sub-Grid Thickness',
                      valueText: '${grid.subThickness.toStringAsFixed(2)} px',
                      value: grid.subThickness,
                      min: 0.25,
                      max: 3.0,
                      divisions: 11,
                      onChanged: (v) => notifier.updateGridConfig(
                        grid.copyWith(subThickness: v),
                        recordHistory: false,
                      ),
                      onChangeEnd: (v) => notifier.updateGridConfig(
                        grid.copyWith(subThickness: v),
                        recordHistory: true,
                      ),
                    ),
                    _SliderRow(
                      label: 'Sub-Grid Opacity',
                      valueText: '${(grid.subOpacity * 100).round()}%',
                      value: grid.subOpacity,
                      min: 0.05,
                      max: 1.0,
                      divisions: 19,
                      onChanged: (v) => notifier.updateGridConfig(
                        grid.copyWith(subOpacity: v),
                        recordHistory: false,
                      ),
                      onChangeEnd: (v) => notifier.updateGridConfig(
                        grid.copyWith(subOpacity: v),
                        recordHistory: true,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto-Fade at Low Zoom'),
                      subtitle: const Text('Dims dense lines when zoomed far out'),
                      value: grid.autoFadeSubGrid,
                      onChanged: (v) => notifier.updateGridConfig(
                        grid.copyWith(autoFadeSubGrid: v),
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        const Divider(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Edge Coordinate Labels'),
          subtitle: const Text('1, 2, 3… horizontally · A, B, C… vertically'),
          value: grid.showGridLabels,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(showGridLabels: v),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Cell Diagonals'),
          subtitle: const Text('Helpful for symmetry and perspective checks'),
          value: grid.showDiagonals,
          onChanged: (v) => notifier.updateGridConfig(
            grid.copyWith(showDiagonals: v),
          ),
        ),
      ],
    );
  }
}

class _ColorSwatchRow extends StatelessWidget {
  const _ColorSwatchRow({
    required this.selectedColorValue,
    required this.tooltipPrefix,
    required this.onSelect,
    required this.onPickCustom,
  });

  final int selectedColorValue;
  final String tooltipPrefix;
  final ValueChanged<int> onSelect;
  final VoidCallback onPickCustom;

  @override
  Widget build(BuildContext context) {
    final isCustom = AppConstants.curatedGridColors.every(
      (p) => p.color.toARGB32() != selectedColorValue,
    );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final preset in AppConstants.curatedGridColors)
          _ColorSwatchButton(
            color: preset.color,
            label: '$tooltipPrefix ${preset.label}',
            selected: selectedColorValue == preset.color.toARGB32(),
            onTap: () => onSelect(preset.color.toARGB32()),
          ),
        Tooltip(
          message: 'Custom $tooltipPrefix HEX / RGB color',
          child: IconButton.outlined(
            onPressed: onPickCustom,
            style: isCustom
                ? IconButton.styleFrom(
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2.0,
                    ),
                  )
                : null,
            icon: isCustom
                ? Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Color(selectedColorValue),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black26),
                    ),
                  )
                : const Icon(Icons.colorize_rounded, size: 18),
          ),
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueText,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      ],
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checkColor =
        color.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label grid color',
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.primary : Colors.black26,
                  width: selected ? 2.5 : 1.0,
                ),
              ),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                scale: selected ? 1.0 : 0.0,
                child: Icon(Icons.check_rounded, size: 18, color: checkColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
