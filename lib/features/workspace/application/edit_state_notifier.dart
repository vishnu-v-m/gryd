import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/constants/app_constants.dart';
import 'package:gryd/core/utils/coordinate_math.dart';
import 'package:gryd/core/utils/wake_lock_service.dart';
import 'package:gryd/features/settings/application/settings_notifier.dart';
import 'package:gryd/features/workspace/domain/edit_state.dart';
import 'package:gryd/features/workspace/domain/grid_config.dart';
import 'package:gryd/features/workspace/domain/paper_size.dart';
import 'package:gryd/features/workspace/domain/source_metadata.dart';

/// Immutable wrapper combining active [EditState] with Undo/Redo stacks.
class EditHistoryState {
  const EditHistoryState({
    required this.current,
    this.undoStack = const [],
    this.redoStack = const [],
  });

  final EditState current;
  final List<EditState> undoStack;
  final List<EditState> redoStack;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
}

final editStateProvider =
    NotifierProvider<EditStateNotifier, EditHistoryState>(EditStateNotifier.new);

class EditStateNotifier extends Notifier<EditHistoryState> {
  @override
  EditHistoryState build() {
    final defaults = ref.read(settingsProvider);
    return EditHistoryState(
      current: EditState(
        gridConfig: defaults.defaultGridConfig,
        keepScreenAwake: defaults.defaultKeepScreenAwake,
      ),
    );
  }

  EditState get _current => state.current;

  /// Clears the currently loaded image and resets editing state to defaults.
  void clearImage() {
    final defaults = ref.read(settingsProvider);
    state = EditHistoryState(
      current: EditState(
        gridConfig: defaults.defaultGridConfig,
        keepScreenAwake: defaults.defaultKeepScreenAwake,
      ),
    );
  }

  void _commit(EditState next, {bool recordHistory = true}) {
    if (next == _current) return;
    if (!recordHistory) {
      state = EditHistoryState(
        current: next,
        undoStack: state.undoStack,
        redoStack: state.redoStack,
      );
      return;
    }

    final nextUndo = <EditState>[...state.undoStack, _current];
    if (nextUndo.length > AppConstants.maxUndoHistory) {
      nextUndo.removeAt(0);
    }
    state = EditHistoryState(
      current: next,
      undoStack: nextUndo,
      redoStack: const [],
    );
  }

  /// Replaces the workspace image and resets non-destructive transforms while
  /// keeping the user's preferred default grid configuration.
  void loadNewImage({
    required String sourcePath,
    required SourceMetadata metadata,
  }) {
    final defaults = ref.read(settingsProvider);
    final keepAwake = _current.keepScreenAwake || defaults.defaultKeepScreenAwake;
    state = EditHistoryState(
      current: EditState(
        sourcePath: sourcePath,
        sourceMetadata: metadata,
        gridConfig: defaults.defaultGridConfig,
        keepScreenAwake: keepAwake,
      ),
    );
    WakeLockService.setEnabled(keepAwake);
  }

  void undo() {
    if (!state.canUndo) return;
    final previous = state.undoStack.last;
    state = EditHistoryState(
      current: previous,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, _current],
    );
    WakeLockService.setEnabled(previous.keepScreenAwake);
  }

  void redo() {
    if (!state.canRedo) return;
    final next = state.redoStack.last;
    state = EditHistoryState(
      current: next,
      undoStack: [...state.undoStack, _current],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
    WakeLockService.setEnabled(next.keepScreenAwake);
  }

  void toggleGrid() {
    updateGridConfig(
      _current.gridConfig.copyWith(enabled: !_current.gridConfig.enabled),
    );
  }

  void toggleBlackAndWhite() {
    _commit(_current.copyWith(isBlackAndWhite: !_current.isBlackAndWhite));
  }

  void toggleKeepScreenAwake() {
    final next = !_current.keepScreenAwake;
    _commit(_current.copyWith(keepScreenAwake: next), recordHistory: false);
    WakeLockService.setEnabled(next);
  }

  void rotateBy90({bool clockwise = true}) {
    final delta = clockwise ? 90.0 : -90.0;
    final nextAngle =
        CoordinateMath.normalizeDegrees(_current.rotationDegrees + delta);
    _commit(_current.copyWith(rotationDegrees: nextAngle));
  }

  void setFineRotation(double fineDegrees, {bool recordHistory = true}) {
    final parts = CoordinateMath.decomposeRotation(_current.rotationDegrees);
    final total = CoordinateMath.normalizeDegrees(
      parts.quarterTurns * 90.0 + fineDegrees.clamp(-45.0, 45.0),
    );
    _commit(
      _current.copyWith(rotationDegrees: total),
      recordHistory: recordHistory,
    );
  }

  void resetRotation() {
    _commit(_current.copyWith(rotationDegrees: 0.0));
  }

  void setCropRect(NormalizedRect rect, {bool recordHistory = true}) {
    _commit(_current.copyWith(cropRect: rect), recordHistory: recordHistory);
  }

  void resetCrop() {
    _commit(_current.copyWith(cropRect: NormalizedRect.full));
  }

  void setPaperSize(PaperSizeConfig paperSize) {
    _commit(_current.copyWith(targetPaperSize: paperSize));
  }

  void swapPaperOrientation() {
    final paper = _current.targetPaperSize;
    _commit(
      _current.copyWith(
        targetPaperSize: paper.copyWith(isLandscape: !paper.isLandscape),
      ),
    );
  }

  void updateGridConfig(GridConfig config, {bool recordHistory = true}) {
    _commit(
      _current.copyWith(gridConfig: config),
      recordHistory: recordHistory,
    );
  }
}
