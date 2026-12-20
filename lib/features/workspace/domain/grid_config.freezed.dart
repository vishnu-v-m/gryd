// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'grid_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GridConfig {

 bool get enabled; GridDivisionMode get divisionMode; int get majorCountX; int get majorCountY; int get majorColorValue; double get majorThickness; double get majorOpacity; GridStrokeMode get strokeMode; bool get subGridEnabled; int get subGridDivisions; int get subColorValue; double get subThickness; double get subOpacity; bool get autoFadeSubGrid; bool get showGridLabels; bool get showDiagonals;
/// Create a copy of GridConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GridConfigCopyWith<GridConfig> get copyWith => _$GridConfigCopyWithImpl<GridConfig>(this as GridConfig, _$identity);

  /// Serializes this GridConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GridConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GridConfig&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.divisionMode, _this.divisionMode) || other.divisionMode == _this.divisionMode)&&(identical(other.majorCountX, _this.majorCountX) || other.majorCountX == _this.majorCountX)&&(identical(other.majorCountY, _this.majorCountY) || other.majorCountY == _this.majorCountY)&&(identical(other.majorColorValue, _this.majorColorValue) || other.majorColorValue == _this.majorColorValue)&&(identical(other.majorThickness, _this.majorThickness) || other.majorThickness == _this.majorThickness)&&(identical(other.majorOpacity, _this.majorOpacity) || other.majorOpacity == _this.majorOpacity)&&(identical(other.strokeMode, _this.strokeMode) || other.strokeMode == _this.strokeMode)&&(identical(other.subGridEnabled, _this.subGridEnabled) || other.subGridEnabled == _this.subGridEnabled)&&(identical(other.subGridDivisions, _this.subGridDivisions) || other.subGridDivisions == _this.subGridDivisions)&&(identical(other.subColorValue, _this.subColorValue) || other.subColorValue == _this.subColorValue)&&(identical(other.subThickness, _this.subThickness) || other.subThickness == _this.subThickness)&&(identical(other.subOpacity, _this.subOpacity) || other.subOpacity == _this.subOpacity)&&(identical(other.autoFadeSubGrid, _this.autoFadeSubGrid) || other.autoFadeSubGrid == _this.autoFadeSubGrid)&&(identical(other.showGridLabels, _this.showGridLabels) || other.showGridLabels == _this.showGridLabels)&&(identical(other.showDiagonals, _this.showDiagonals) || other.showDiagonals == _this.showDiagonals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GridConfig;
  return Object.hash(runtimeType,_this.enabled,_this.divisionMode,_this.majorCountX,_this.majorCountY,_this.majorColorValue,_this.majorThickness,_this.majorOpacity,_this.strokeMode,_this.subGridEnabled,_this.subGridDivisions,_this.subColorValue,_this.subThickness,_this.subOpacity,_this.autoFadeSubGrid,_this.showGridLabels,_this.showDiagonals);
}

@override
String toString() {
  final _this = this as GridConfig;
  return 'GridConfig(enabled: ${_this.enabled}, divisionMode: ${_this.divisionMode}, majorCountX: ${_this.majorCountX}, majorCountY: ${_this.majorCountY}, majorColorValue: ${_this.majorColorValue}, majorThickness: ${_this.majorThickness}, majorOpacity: ${_this.majorOpacity}, strokeMode: ${_this.strokeMode}, subGridEnabled: ${_this.subGridEnabled}, subGridDivisions: ${_this.subGridDivisions}, subColorValue: ${_this.subColorValue}, subThickness: ${_this.subThickness}, subOpacity: ${_this.subOpacity}, autoFadeSubGrid: ${_this.autoFadeSubGrid}, showGridLabels: ${_this.showGridLabels}, showDiagonals: ${_this.showDiagonals})';
}


}

/// @nodoc
abstract mixin class $GridConfigCopyWith<$Res>  {
  factory $GridConfigCopyWith(GridConfig value, $Res Function(GridConfig) _then) = _$GridConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, GridDivisionMode divisionMode, int majorCountX, int majorCountY, int majorColorValue, double majorThickness, double majorOpacity, GridStrokeMode strokeMode, bool subGridEnabled, int subGridDivisions, int subColorValue, double subThickness, double subOpacity, bool autoFadeSubGrid, bool showGridLabels, bool showDiagonals
});




}
/// @nodoc
class _$GridConfigCopyWithImpl<$Res>
    implements $GridConfigCopyWith<$Res> {
  _$GridConfigCopyWithImpl(this._self, this._then);

  final GridConfig _self;
  final $Res Function(GridConfig) _then;

/// Create a copy of GridConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? divisionMode = null,Object? majorCountX = null,Object? majorCountY = null,Object? majorColorValue = null,Object? majorThickness = null,Object? majorOpacity = null,Object? strokeMode = null,Object? subGridEnabled = null,Object? subGridDivisions = null,Object? subColorValue = null,Object? subThickness = null,Object? subOpacity = null,Object? autoFadeSubGrid = null,Object? showGridLabels = null,Object? showDiagonals = null,}) {
  return _then(GridConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,divisionMode: null == divisionMode ? _self.divisionMode : divisionMode // ignore: cast_nullable_to_non_nullable
as GridDivisionMode,majorCountX: null == majorCountX ? _self.majorCountX : majorCountX // ignore: cast_nullable_to_non_nullable
as int,majorCountY: null == majorCountY ? _self.majorCountY : majorCountY // ignore: cast_nullable_to_non_nullable
as int,majorColorValue: null == majorColorValue ? _self.majorColorValue : majorColorValue // ignore: cast_nullable_to_non_nullable
as int,majorThickness: null == majorThickness ? _self.majorThickness : majorThickness // ignore: cast_nullable_to_non_nullable
as double,majorOpacity: null == majorOpacity ? _self.majorOpacity : majorOpacity // ignore: cast_nullable_to_non_nullable
as double,strokeMode: null == strokeMode ? _self.strokeMode : strokeMode // ignore: cast_nullable_to_non_nullable
as GridStrokeMode,subGridEnabled: null == subGridEnabled ? _self.subGridEnabled : subGridEnabled // ignore: cast_nullable_to_non_nullable
as bool,subGridDivisions: null == subGridDivisions ? _self.subGridDivisions : subGridDivisions // ignore: cast_nullable_to_non_nullable
as int,subColorValue: null == subColorValue ? _self.subColorValue : subColorValue // ignore: cast_nullable_to_non_nullable
as int,subThickness: null == subThickness ? _self.subThickness : subThickness // ignore: cast_nullable_to_non_nullable
as double,subOpacity: null == subOpacity ? _self.subOpacity : subOpacity // ignore: cast_nullable_to_non_nullable
as double,autoFadeSubGrid: null == autoFadeSubGrid ? _self.autoFadeSubGrid : autoFadeSubGrid // ignore: cast_nullable_to_non_nullable
as bool,showGridLabels: null == showGridLabels ? _self.showGridLabels : showGridLabels // ignore: cast_nullable_to_non_nullable
as bool,showDiagonals: null == showDiagonals ? _self.showDiagonals : showDiagonals // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GridConfig].
extension GridConfigPatterns on GridConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GridConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GridConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GridConfig value)  $default,){
final _that = this;
switch (_that) {
case _GridConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GridConfig value)?  $default,){
final _that = this;
switch (_that) {
case _GridConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  GridDivisionMode divisionMode,  int majorCountX,  int majorCountY,  int majorColorValue,  double majorThickness,  double majorOpacity,  GridStrokeMode strokeMode,  bool subGridEnabled,  int subGridDivisions,  int subColorValue,  double subThickness,  double subOpacity,  bool autoFadeSubGrid,  bool showGridLabels,  bool showDiagonals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GridConfig() when $default != null:
return $default(_that.enabled,_that.divisionMode,_that.majorCountX,_that.majorCountY,_that.majorColorValue,_that.majorThickness,_that.majorOpacity,_that.strokeMode,_that.subGridEnabled,_that.subGridDivisions,_that.subColorValue,_that.subThickness,_that.subOpacity,_that.autoFadeSubGrid,_that.showGridLabels,_that.showDiagonals);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  GridDivisionMode divisionMode,  int majorCountX,  int majorCountY,  int majorColorValue,  double majorThickness,  double majorOpacity,  GridStrokeMode strokeMode,  bool subGridEnabled,  int subGridDivisions,  int subColorValue,  double subThickness,  double subOpacity,  bool autoFadeSubGrid,  bool showGridLabels,  bool showDiagonals)  $default,) {final _that = this;
switch (_that) {
case _GridConfig():
return $default(_that.enabled,_that.divisionMode,_that.majorCountX,_that.majorCountY,_that.majorColorValue,_that.majorThickness,_that.majorOpacity,_that.strokeMode,_that.subGridEnabled,_that.subGridDivisions,_that.subColorValue,_that.subThickness,_that.subOpacity,_that.autoFadeSubGrid,_that.showGridLabels,_that.showDiagonals);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  GridDivisionMode divisionMode,  int majorCountX,  int majorCountY,  int majorColorValue,  double majorThickness,  double majorOpacity,  GridStrokeMode strokeMode,  bool subGridEnabled,  int subGridDivisions,  int subColorValue,  double subThickness,  double subOpacity,  bool autoFadeSubGrid,  bool showGridLabels,  bool showDiagonals)?  $default,) {final _that = this;
switch (_that) {
case _GridConfig() when $default != null:
return $default(_that.enabled,_that.divisionMode,_that.majorCountX,_that.majorCountY,_that.majorColorValue,_that.majorThickness,_that.majorOpacity,_that.strokeMode,_that.subGridEnabled,_that.subGridDivisions,_that.subColorValue,_that.subThickness,_that.subOpacity,_that.autoFadeSubGrid,_that.showGridLabels,_that.showDiagonals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GridConfig implements GridConfig {
  const _GridConfig({this.enabled = true, this.divisionMode = GridDivisionMode.squareCells, this.majorCountX = 6, this.majorCountY = 8, this.majorColorValue = 0xFFE53935, this.majorThickness = 1.5, this.majorOpacity = 0.85, this.strokeMode = GridStrokeMode.screenSpace, this.subGridEnabled = false, this.subGridDivisions = 5, this.subColorValue = 0xFFE53935, this.subThickness = 0.75, this.subOpacity = 0.4, this.autoFadeSubGrid = true, this.showGridLabels = false, this.showDiagonals = false});
  factory _GridConfig.fromJson(Map<String, dynamic> json) => _$GridConfigFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  GridDivisionMode divisionMode;
@override@JsonKey() final  int majorCountX;
@override@JsonKey() final  int majorCountY;
@override@JsonKey() final  int majorColorValue;
@override@JsonKey() final  double majorThickness;
@override@JsonKey() final  double majorOpacity;
@override@JsonKey() final  GridStrokeMode strokeMode;
@override@JsonKey() final  bool subGridEnabled;
@override@JsonKey() final  int subGridDivisions;
@override@JsonKey() final  int subColorValue;
@override@JsonKey() final  double subThickness;
@override@JsonKey() final  double subOpacity;
@override@JsonKey() final  bool autoFadeSubGrid;
@override@JsonKey() final  bool showGridLabels;
@override@JsonKey() final  bool showDiagonals;

/// Create a copy of GridConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GridConfigCopyWith<_GridConfig> get copyWith => __$GridConfigCopyWithImpl<_GridConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GridConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GridConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.divisionMode, divisionMode) || other.divisionMode == divisionMode)&&(identical(other.majorCountX, majorCountX) || other.majorCountX == majorCountX)&&(identical(other.majorCountY, majorCountY) || other.majorCountY == majorCountY)&&(identical(other.majorColorValue, majorColorValue) || other.majorColorValue == majorColorValue)&&(identical(other.majorThickness, majorThickness) || other.majorThickness == majorThickness)&&(identical(other.majorOpacity, majorOpacity) || other.majorOpacity == majorOpacity)&&(identical(other.strokeMode, strokeMode) || other.strokeMode == strokeMode)&&(identical(other.subGridEnabled, subGridEnabled) || other.subGridEnabled == subGridEnabled)&&(identical(other.subGridDivisions, subGridDivisions) || other.subGridDivisions == subGridDivisions)&&(identical(other.subColorValue, subColorValue) || other.subColorValue == subColorValue)&&(identical(other.subThickness, subThickness) || other.subThickness == subThickness)&&(identical(other.subOpacity, subOpacity) || other.subOpacity == subOpacity)&&(identical(other.autoFadeSubGrid, autoFadeSubGrid) || other.autoFadeSubGrid == autoFadeSubGrid)&&(identical(other.showGridLabels, showGridLabels) || other.showGridLabels == showGridLabels)&&(identical(other.showDiagonals, showDiagonals) || other.showDiagonals == showDiagonals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,divisionMode,majorCountX,majorCountY,majorColorValue,majorThickness,majorOpacity,strokeMode,subGridEnabled,subGridDivisions,subColorValue,subThickness,subOpacity,autoFadeSubGrid,showGridLabels,showDiagonals);
}

@override
String toString() {
    return 'GridConfig(enabled: $enabled, divisionMode: $divisionMode, majorCountX: $majorCountX, majorCountY: $majorCountY, majorColorValue: $majorColorValue, majorThickness: $majorThickness, majorOpacity: $majorOpacity, strokeMode: $strokeMode, subGridEnabled: $subGridEnabled, subGridDivisions: $subGridDivisions, subColorValue: $subColorValue, subThickness: $subThickness, subOpacity: $subOpacity, autoFadeSubGrid: $autoFadeSubGrid, showGridLabels: $showGridLabels, showDiagonals: $showDiagonals)';
}


}

/// @nodoc
abstract mixin class _$GridConfigCopyWith<$Res> implements $GridConfigCopyWith<$Res> {
  factory _$GridConfigCopyWith(_GridConfig value, $Res Function(_GridConfig) _then) = __$GridConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, GridDivisionMode divisionMode, int majorCountX, int majorCountY, int majorColorValue, double majorThickness, double majorOpacity, GridStrokeMode strokeMode, bool subGridEnabled, int subGridDivisions, int subColorValue, double subThickness, double subOpacity, bool autoFadeSubGrid, bool showGridLabels, bool showDiagonals
});




}
/// @nodoc
class __$GridConfigCopyWithImpl<$Res>
    implements _$GridConfigCopyWith<$Res> {
  __$GridConfigCopyWithImpl(this._self, this._then);

  final _GridConfig _self;
  final $Res Function(_GridConfig) _then;

/// Create a copy of GridConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? divisionMode = null,Object? majorCountX = null,Object? majorCountY = null,Object? majorColorValue = null,Object? majorThickness = null,Object? majorOpacity = null,Object? strokeMode = null,Object? subGridEnabled = null,Object? subGridDivisions = null,Object? subColorValue = null,Object? subThickness = null,Object? subOpacity = null,Object? autoFadeSubGrid = null,Object? showGridLabels = null,Object? showDiagonals = null,}) {
  return _then(_GridConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,divisionMode: null == divisionMode ? _self.divisionMode : divisionMode // ignore: cast_nullable_to_non_nullable
as GridDivisionMode,majorCountX: null == majorCountX ? _self.majorCountX : majorCountX // ignore: cast_nullable_to_non_nullable
as int,majorCountY: null == majorCountY ? _self.majorCountY : majorCountY // ignore: cast_nullable_to_non_nullable
as int,majorColorValue: null == majorColorValue ? _self.majorColorValue : majorColorValue // ignore: cast_nullable_to_non_nullable
as int,majorThickness: null == majorThickness ? _self.majorThickness : majorThickness // ignore: cast_nullable_to_non_nullable
as double,majorOpacity: null == majorOpacity ? _self.majorOpacity : majorOpacity // ignore: cast_nullable_to_non_nullable
as double,strokeMode: null == strokeMode ? _self.strokeMode : strokeMode // ignore: cast_nullable_to_non_nullable
as GridStrokeMode,subGridEnabled: null == subGridEnabled ? _self.subGridEnabled : subGridEnabled // ignore: cast_nullable_to_non_nullable
as bool,subGridDivisions: null == subGridDivisions ? _self.subGridDivisions : subGridDivisions // ignore: cast_nullable_to_non_nullable
as int,subColorValue: null == subColorValue ? _self.subColorValue : subColorValue // ignore: cast_nullable_to_non_nullable
as int,subThickness: null == subThickness ? _self.subThickness : subThickness // ignore: cast_nullable_to_non_nullable
as double,subOpacity: null == subOpacity ? _self.subOpacity : subOpacity // ignore: cast_nullable_to_non_nullable
as double,autoFadeSubGrid: null == autoFadeSubGrid ? _self.autoFadeSubGrid : autoFadeSubGrid // ignore: cast_nullable_to_non_nullable
as bool,showGridLabels: null == showGridLabels ? _self.showGridLabels : showGridLabels // ignore: cast_nullable_to_non_nullable
as bool,showDiagonals: null == showDiagonals ? _self.showDiagonals : showDiagonals // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
