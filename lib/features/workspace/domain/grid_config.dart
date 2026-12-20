import 'package:freezed_annotation/freezed_annotation.dart';

part 'grid_config.freezed.dart';
part 'grid_config.g.dart';

/// How grid line stroke width behaves while zooming.
enum GridStrokeMode {
  /// Constant visual thickness regardless of zoom level.
  screenSpace,

  /// Proportional to image pixels so on-screen matches export proportions.
  imageSpace,
}

/// Mode for deriving major grid cell dimensions.
enum GridDivisionMode {
  /// User specifies explicit horizontal and vertical cell counts.
  rowsAndColumns,

  /// User specifies columns; rows are computed automatically to form square cells.
  squareCells,
}

/// Immutable configuration for primary and precision sub-grids.
@freezed
abstract class GridConfig with _$GridConfig {
  const factory GridConfig({
    @Default(true) bool enabled,
    @Default(GridDivisionMode.squareCells) GridDivisionMode divisionMode,
    @Default(6) int majorCountX,
    @Default(8) int majorCountY,
    @Default(0xFFE53935) int majorColorValue,
    @Default(1.5) double majorThickness,
    @Default(0.85) double majorOpacity,
    @Default(GridStrokeMode.screenSpace) GridStrokeMode strokeMode,
    @Default(false) bool subGridEnabled,
    @Default(5) int subGridDivisions, // 5 or 10
    @Default(0xFFE53935) int subColorValue,
    @Default(0.75) double subThickness,
    @Default(0.4) double subOpacity,
    @Default(true) bool autoFadeSubGrid,
    @Default(false) bool showGridLabels,
    @Default(false) bool showDiagonals,
  }) = _GridConfig;

  factory GridConfig.fromJson(Map<String, dynamic> json) =>
      _$GridConfigFromJson(json);
}
