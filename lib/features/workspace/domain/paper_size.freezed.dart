// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paper_size.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaperSizeConfig {

 String get presetId; double get customWidth; double get customHeight; MeasurementUnit get unit; int get dpi; bool get isLandscape; FitMode get fitMode;
/// Create a copy of PaperSizeConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaperSizeConfigCopyWith<PaperSizeConfig> get copyWith => _$PaperSizeConfigCopyWithImpl<PaperSizeConfig>(this as PaperSizeConfig, _$identity);

  /// Serializes this PaperSizeConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaperSizeConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaperSizeConfig&&(identical(other.presetId, _this.presetId) || other.presetId == _this.presetId)&&(identical(other.customWidth, _this.customWidth) || other.customWidth == _this.customWidth)&&(identical(other.customHeight, _this.customHeight) || other.customHeight == _this.customHeight)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.dpi, _this.dpi) || other.dpi == _this.dpi)&&(identical(other.isLandscape, _this.isLandscape) || other.isLandscape == _this.isLandscape)&&(identical(other.fitMode, _this.fitMode) || other.fitMode == _this.fitMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaperSizeConfig;
  return Object.hash(runtimeType,_this.presetId,_this.customWidth,_this.customHeight,_this.unit,_this.dpi,_this.isLandscape,_this.fitMode);
}

@override
String toString() {
  final _this = this as PaperSizeConfig;
  return 'PaperSizeConfig(presetId: ${_this.presetId}, customWidth: ${_this.customWidth}, customHeight: ${_this.customHeight}, unit: ${_this.unit}, dpi: ${_this.dpi}, isLandscape: ${_this.isLandscape}, fitMode: ${_this.fitMode})';
}


}

/// @nodoc
abstract mixin class $PaperSizeConfigCopyWith<$Res>  {
  factory $PaperSizeConfigCopyWith(PaperSizeConfig value, $Res Function(PaperSizeConfig) _then) = _$PaperSizeConfigCopyWithImpl;
@useResult
$Res call({
 String presetId, double customWidth, double customHeight, MeasurementUnit unit, int dpi, bool isLandscape, FitMode fitMode
});




}
/// @nodoc
class _$PaperSizeConfigCopyWithImpl<$Res>
    implements $PaperSizeConfigCopyWith<$Res> {
  _$PaperSizeConfigCopyWithImpl(this._self, this._then);

  final PaperSizeConfig _self;
  final $Res Function(PaperSizeConfig) _then;

/// Create a copy of PaperSizeConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? presetId = null,Object? customWidth = null,Object? customHeight = null,Object? unit = null,Object? dpi = null,Object? isLandscape = null,Object? fitMode = null,}) {
  return _then(PaperSizeConfig(
presetId: null == presetId ? _self.presetId : presetId // ignore: cast_nullable_to_non_nullable
as String,customWidth: null == customWidth ? _self.customWidth : customWidth // ignore: cast_nullable_to_non_nullable
as double,customHeight: null == customHeight ? _self.customHeight : customHeight // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasurementUnit,dpi: null == dpi ? _self.dpi : dpi // ignore: cast_nullable_to_non_nullable
as int,isLandscape: null == isLandscape ? _self.isLandscape : isLandscape // ignore: cast_nullable_to_non_nullable
as bool,fitMode: null == fitMode ? _self.fitMode : fitMode // ignore: cast_nullable_to_non_nullable
as FitMode,
  ));
}

}


/// Adds pattern-matching-related methods to [PaperSizeConfig].
extension PaperSizeConfigPatterns on PaperSizeConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaperSizeConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaperSizeConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaperSizeConfig value)  $default,){
final _that = this;
switch (_that) {
case _PaperSizeConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaperSizeConfig value)?  $default,){
final _that = this;
switch (_that) {
case _PaperSizeConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String presetId,  double customWidth,  double customHeight,  MeasurementUnit unit,  int dpi,  bool isLandscape,  FitMode fitMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaperSizeConfig() when $default != null:
return $default(_that.presetId,_that.customWidth,_that.customHeight,_that.unit,_that.dpi,_that.isLandscape,_that.fitMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String presetId,  double customWidth,  double customHeight,  MeasurementUnit unit,  int dpi,  bool isLandscape,  FitMode fitMode)  $default,) {final _that = this;
switch (_that) {
case _PaperSizeConfig():
return $default(_that.presetId,_that.customWidth,_that.customHeight,_that.unit,_that.dpi,_that.isLandscape,_that.fitMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String presetId,  double customWidth,  double customHeight,  MeasurementUnit unit,  int dpi,  bool isLandscape,  FitMode fitMode)?  $default,) {final _that = this;
switch (_that) {
case _PaperSizeConfig() when $default != null:
return $default(_that.presetId,_that.customWidth,_that.customHeight,_that.unit,_that.dpi,_that.isLandscape,_that.fitMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaperSizeConfig extends PaperSizeConfig {
  const _PaperSizeConfig({this.presetId = PaperPresets.originalId, this.customWidth = 210.0, this.customHeight = 297.0, this.unit = MeasurementUnit.mm, this.dpi = 300, this.isLandscape = false, this.fitMode = FitMode.contain}): super._();
  factory _PaperSizeConfig.fromJson(Map<String, dynamic> json) => _$PaperSizeConfigFromJson(json);

@override@JsonKey() final  String presetId;
@override@JsonKey() final  double customWidth;
@override@JsonKey() final  double customHeight;
@override@JsonKey() final  MeasurementUnit unit;
@override@JsonKey() final  int dpi;
@override@JsonKey() final  bool isLandscape;
@override@JsonKey() final  FitMode fitMode;

/// Create a copy of PaperSizeConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaperSizeConfigCopyWith<_PaperSizeConfig> get copyWith => __$PaperSizeConfigCopyWithImpl<_PaperSizeConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaperSizeConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaperSizeConfig&&(identical(other.presetId, presetId) || other.presetId == presetId)&&(identical(other.customWidth, customWidth) || other.customWidth == customWidth)&&(identical(other.customHeight, customHeight) || other.customHeight == customHeight)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.dpi, dpi) || other.dpi == dpi)&&(identical(other.isLandscape, isLandscape) || other.isLandscape == isLandscape)&&(identical(other.fitMode, fitMode) || other.fitMode == fitMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,presetId,customWidth,customHeight,unit,dpi,isLandscape,fitMode);
}

@override
String toString() {
    return 'PaperSizeConfig(presetId: $presetId, customWidth: $customWidth, customHeight: $customHeight, unit: $unit, dpi: $dpi, isLandscape: $isLandscape, fitMode: $fitMode)';
}


}

/// @nodoc
abstract mixin class _$PaperSizeConfigCopyWith<$Res> implements $PaperSizeConfigCopyWith<$Res> {
  factory _$PaperSizeConfigCopyWith(_PaperSizeConfig value, $Res Function(_PaperSizeConfig) _then) = __$PaperSizeConfigCopyWithImpl;
@override @useResult
$Res call({
 String presetId, double customWidth, double customHeight, MeasurementUnit unit, int dpi, bool isLandscape, FitMode fitMode
});




}
/// @nodoc
class __$PaperSizeConfigCopyWithImpl<$Res>
    implements _$PaperSizeConfigCopyWith<$Res> {
  __$PaperSizeConfigCopyWithImpl(this._self, this._then);

  final _PaperSizeConfig _self;
  final $Res Function(_PaperSizeConfig) _then;

/// Create a copy of PaperSizeConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? presetId = null,Object? customWidth = null,Object? customHeight = null,Object? unit = null,Object? dpi = null,Object? isLandscape = null,Object? fitMode = null,}) {
  return _then(_PaperSizeConfig(
presetId: null == presetId ? _self.presetId : presetId // ignore: cast_nullable_to_non_nullable
as String,customWidth: null == customWidth ? _self.customWidth : customWidth // ignore: cast_nullable_to_non_nullable
as double,customHeight: null == customHeight ? _self.customHeight : customHeight // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasurementUnit,dpi: null == dpi ? _self.dpi : dpi // ignore: cast_nullable_to_non_nullable
as int,isLandscape: null == isLandscape ? _self.isLandscape : isLandscape // ignore: cast_nullable_to_non_nullable
as bool,fitMode: null == fitMode ? _self.fitMode : fitMode // ignore: cast_nullable_to_non_nullable
as FitMode,
  ));
}


}

// dart format on
