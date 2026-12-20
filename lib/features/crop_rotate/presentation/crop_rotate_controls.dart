import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/features/crop_rotate/application/crop_settings_provider.dart';
import 'package:gryd/features/workspace/application/edit_state_notifier.dart';
import 'package:material_ui/material_ui.dart';

/// Shared non-destructive Crop & Rotate controls used in both the desktop
/// inspector panel and the mobile modal bottom sheet.
class CropRotateControls extends ConsumerWidget {
  const CropRotateControls({
    super.key,
    required this.isCropMode,
    required this.onToggleCropMode,
  });

  final bool isCropMode;
  final VoidCallback onToggleCropMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(editStateProvider).current;
    final notifier = ref.read(editStateProvider.notifier);
    final lockAspect = ref.watch(cropAspectLockProvider);
    final lockNotifier = ref.read(cropAspectLockProvider.notifier);
    final rotation = CoordinateMath.decomposeRotation(edit.rotationDegrees);
    final scheme = Theme.of(context).colorScheme;

    final ratioLabel = edit.targetPaperSize.isOriginal
        ? 'Original image ratio'
        : edit.targetPaperSize.displayName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Interactive crop mode switch.
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Interactive Crop'),
          subtitle: Text(
            isCropMode
                ? 'Drag corner handles directly on the image'
                : edit.cropRect.isFull
                    ? 'Full image (no crop applied)'
                    : 'Cropped to ${edit.croppedPixelSize.width} × ${edit.croppedPixelSize.height} px',
          ),
          value: isCropMode,
          onChanged: edit.hasImage ? (_) => onToggleCropMode() : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Keep Aspect Ratio'),
          subtitle: Text(
            lockAspect ? 'Locked to $ratioLabel' : 'Free-form cropping',
          ),
          value: lockAspect,
          onChanged: edit.hasImage ? lockNotifier.setLocked : null,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: edit.hasImage && !edit.cropRect.isFull
                    ? notifier.resetCrop
                    : null,
                icon: const Icon(Icons.crop_free_rounded, size: 18),
                label: const Text('Reset Crop'),
              ),
            ),
          ],
        ),
        const Divider(height: 28),
        Text(
          'Rotation',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: edit.hasImage
                    ? () => notifier.rotateBy90(clockwise: false)
                    : null,
                icon: const Icon(Icons.rotate_left_rounded),
                label: const Text('-90°'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: edit.hasImage
                    ? () => notifier.rotateBy90(clockwise: true)
                    : null,
                icon: const Icon(Icons.rotate_right_rounded),
                label: const Text('+90°'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fine Angle',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${rotation.fineDegrees >= 0 ? '+' : ''}${rotation.fineDegrees.toStringAsFixed(1)}°',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ],
        ),
        Slider(
          value: rotation.fineDegrees.clamp(-45.0, 45.0),
          min: -45.0,
          max: 45.0,
          divisions: 180,
          label: '${rotation.fineDegrees.toStringAsFixed(1)}°',
          onChanged: edit.hasImage
              ? (val) => notifier.setFineRotation(val, recordHistory: false)
              : null,
          onChangeEnd: edit.hasImage
              ? (val) => notifier.setFineRotation(val, recordHistory: true)
              : null,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: edit.hasImage && edit.rotationDegrees != 0.0
                ? notifier.resetRotation
                : null,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reset Rotation'),
          ),
        ),
      ],
    );
  }
}
