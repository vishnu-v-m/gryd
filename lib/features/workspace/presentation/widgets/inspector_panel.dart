import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/theme/app_theme.dart';
import 'package:gryd/features/crop_rotate/presentation/crop_rotate_controls.dart';
import 'package:gryd/features/workspace/presentation/widgets/grid_controls_sheet.dart';
import 'package:gryd/features/workspace/presentation/widgets/paper_size_controls.dart';
import 'package:material_ui/material_ui.dart';

/// Persistent collapsible 320px right-hand Material 3 inspector panel used on
/// tablets and desktop platforms so controls never cover the artwork.
class InspectorPanel extends StatefulWidget {
  const InspectorPanel({
    super.key,
    required this.isCropMode,
    required this.onToggleCropMode,
  });

  final bool isCropMode;
  final VoidCallback onToggleCropMode;

  @override
  State<InspectorPanel> createState() => _InspectorPanelState();
}

class _InspectorPanelState extends State<InspectorPanel> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final studio = context.studioColors;

    return Material(
      color: scheme.surfaceContainerLow,
      child: Container(
        width: AppConstants.inspectorWidth,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: studio.panelBorder, width: 1),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Grid'),
                    icon: Icon(Icons.grid_on_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Crop'),
                    icon: Icon(Icons.crop_rotate_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: 2,
                    label: Text('Paper'),
                    icon: Icon(Icons.aspect_ratio_rounded, size: 16),
                  ),
                ],
                selected: {_tabIndex},
                onSelectionChanged: (sel) =>
                    setState(() => _tabIndex = sel.first),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(_tabIndex),
                    child: switch (_tabIndex) {
                      0 => const GridControls(),
                      1 => CropRotateControls(
                          isCropMode: widget.isCropMode,
                          onToggleCropMode: widget.onToggleCropMode,
                        ),
                      _ => const PaperSizeControls(),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
