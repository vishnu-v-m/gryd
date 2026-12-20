// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditState {

 String? get sourcePath; SourceMetadata? get sourceMetadata; double get rotationDegrees; NormalizedRect get cropRect; PaperSizeConfig get targetPaperSize; bool get isBlackAndWhite; GridConfig get gridConfig; bool get keepScreenAwake;
/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditStateCopyWith<EditState> get copyWith => _$EditStateCopyWithImpl<EditState>(this as EditState, _$identity);

  /// Serializes this EditState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EditState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditState&&(identical(other.sourcePath, _this.sourcePath) || other.sourcePath == _this.sourcePath)&&(identical(other.sourceMetadata, _this.sourceMetadata) || other.sourceMetadata == _this.sourceMetadata)&&(identical(other.rotationDegrees, _this.rotationDegrees) || other.rotationDegrees == _this.rotationDegrees)&&(identical(other.cropRect, _this.cropRect) || other.cropRect == _this.cropRect)&&(identical(other.targetPaperSize, _this.targetPaperSize) || other.targetPaperSize == _this.targetPaperSize)&&(identical(other.isBlackAndWhite, _this.isBlackAndWhite) || other.isBlackAndWhite == _this.isBlackAndWhite)&&(identical(other.gridConfig, _this.gridConfig) || other.gridConfig == _this.gridConfig)&&(identical(other.keepScreenAwake, _this.keepScreenAwake) || other.keepScreenAwake == _this.keepScreenAwake));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EditState;
  return Object.hash(runtimeType,_this.sourcePath,_this.sourceMetadata,_this.rotationDegrees,_this.cropRect,_this.targetPaperSize,_this.isBlackAndWhite,_this.gridConfig,_this.keepScreenAwake);
}

@override
String toString() {
  final _this = this as EditState;
  return 'EditState(sourcePath: ${_this.sourcePath}, sourceMetadata: ${_this.sourceMetadata}, rotationDegrees: ${_this.rotationDegrees}, cropRect: ${_this.cropRect}, targetPaperSize: ${_this.targetPaperSize}, isBlackAndWhite: ${_this.isBlackAndWhite}, gridConfig: ${_this.gridConfig}, keepScreenAwake: ${_this.keepScreenAwake})';
}


}

/// @nodoc
abstract mixin class $EditStateCopyWith<$Res>  {
  factory $EditStateCopyWith(EditState value, $Res Function(EditState) _then) = _$EditStateCopyWithImpl;
@useResult
$Res call({
 String? sourcePath, SourceMetadata? sourceMetadata, double rotationDegrees, NormalizedRect cropRect, PaperSizeConfig targetPaperSize, bool isBlackAndWhite, GridConfig gridConfig, bool keepScreenAwake
});


$SourceMetadataCopyWith<$Res>? get sourceMetadata;$NormalizedRectCopyWith<$Res> get cropRect;$PaperSizeConfigCopyWith<$Res> get targetPaperSize;$GridConfigCopyWith<$Res> get gridConfig;

}
/// @nodoc
class _$EditStateCopyWithImpl<$Res>
    implements $EditStateCopyWith<$Res> {
  _$EditStateCopyWithImpl(this._self, this._then);

  final EditState _self;
  final $Res Function(EditState) _then;

/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sourcePath = freezed,Object? sourceMetadata = freezed,Object? rotationDegrees = null,Object? cropRect = null,Object? targetPaperSize = null,Object? isBlackAndWhite = null,Object? gridConfig = null,Object? keepScreenAwake = null,}) {
  return _then(EditState(
sourcePath: freezed == sourcePath ? _self.sourcePath : sourcePath // ignore: cast_nullable_to_non_nullable
as String?,sourceMetadata: freezed == sourceMetadata ? _self.sourceMetadata : sourceMetadata // ignore: cast_nullable_to_non_nullable
as SourceMetadata?,rotationDegrees: null == rotationDegrees ? _self.rotationDegrees : rotationDegrees // ignore: cast_nullable_to_non_nullable
as double,cropRect: null == cropRect ? _self.cropRect : cropRect // ignore: cast_nullable_to_non_nullable
as NormalizedRect,targetPaperSize: null == targetPaperSize ? _self.targetPaperSize : targetPaperSize // ignore: cast_nullable_to_non_nullable
as PaperSizeConfig,isBlackAndWhite: null == isBlackAndWhite ? _self.isBlackAndWhite : isBlackAndWhite // ignore: cast_nullable_to_non_nullable
as bool,gridConfig: null == gridConfig ? _self.gridConfig : gridConfig // ignore: cast_nullable_to_non_nullable
as GridConfig,keepScreenAwake: null == keepScreenAwake ? _self.keepScreenAwake : keepScreenAwake // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SourceMetadataCopyWith<$Res>? get sourceMetadata {
    if (_self.sourceMetadata == null) {
    return null;
  }

  return $SourceMetadataCopyWith<$Res>(_self.sourceMetadata!, (value) {
    return _then(_self.copyWith(sourceMetadata: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NormalizedRectCopyWith<$Res> get cropRect {
  
  return $NormalizedRectCopyWith<$Res>(_self.cropRect, (value) {
    return _then(_self.copyWith(cropRect: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaperSizeConfigCopyWith<$Res> get targetPaperSize {
  
  return $PaperSizeConfigCopyWith<$Res>(_self.targetPaperSize, (value) {
    return _then(_self.copyWith(targetPaperSize: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GridConfigCopyWith<$Res> get gridConfig {
  
  return $GridConfigCopyWith<$Res>(_self.gridConfig, (value) {
    return _then(_self.copyWith(gridConfig: value));
  });
}
}


/// Adds pattern-matching-related methods to [EditState].
extension EditStatePatterns on EditState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditState value)  $default,){
final _that = this;
switch (_that) {
case _EditState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditState value)?  $default,){
final _that = this;
switch (_that) {
case _EditState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? sourcePath,  SourceMetadata? sourceMetadata,  double rotationDegrees,  NormalizedRect cropRect,  PaperSizeConfig targetPaperSize,  bool isBlackAndWhite,  GridConfig gridConfig,  bool keepScreenAwake)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditState() when $default != null:
return $default(_that.sourcePath,_that.sourceMetadata,_that.rotationDegrees,_that.cropRect,_that.targetPaperSize,_that.isBlackAndWhite,_that.gridConfig,_that.keepScreenAwake);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? sourcePath,  SourceMetadata? sourceMetadata,  double rotationDegrees,  NormalizedRect cropRect,  PaperSizeConfig targetPaperSize,  bool isBlackAndWhite,  GridConfig gridConfig,  bool keepScreenAwake)  $default,) {final _that = this;
switch (_that) {
case _EditState():
return $default(_that.sourcePath,_that.sourceMetadata,_that.rotationDegrees,_that.cropRect,_that.targetPaperSize,_that.isBlackAndWhite,_that.gridConfig,_that.keepScreenAwake);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? sourcePath,  SourceMetadata? sourceMetadata,  double rotationDegrees,  NormalizedRect cropRect,  PaperSizeConfig targetPaperSize,  bool isBlackAndWhite,  GridConfig gridConfig,  bool keepScreenAwake)?  $default,) {final _that = this;
switch (_that) {
case _EditState() when $default != null:
return $default(_that.sourcePath,_that.sourceMetadata,_that.rotationDegrees,_that.cropRect,_that.targetPaperSize,_that.isBlackAndWhite,_that.gridConfig,_that.keepScreenAwake);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EditState extends EditState {
  const _EditState({this.sourcePath, this.sourceMetadata, this.rotationDegrees = 0.0, this.cropRect = NormalizedRect.full, this.targetPaperSize = const PaperSizeConfig(), this.isBlackAndWhite = false, this.gridConfig = const GridConfig(), this.keepScreenAwake = false}): super._();
  factory _EditState.fromJson(Map<String, dynamic> json) => _$EditStateFromJson(json);

@override final  String? sourcePath;
@override final  SourceMetadata? sourceMetadata;
@override@JsonKey() final  double rotationDegrees;
@override@JsonKey() final  NormalizedRect cropRect;
@override@JsonKey() final  PaperSizeConfig targetPaperSize;
@override@JsonKey() final  bool isBlackAndWhite;
@override@JsonKey() final  GridConfig gridConfig;
@override@JsonKey() final  bool keepScreenAwake;

/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditStateCopyWith<_EditState> get copyWith => __$EditStateCopyWithImpl<_EditState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EditStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditState&&(identical(other.sourcePath, sourcePath) || other.sourcePath == sourcePath)&&(identical(other.sourceMetadata, sourceMetadata) || other.sourceMetadata == sourceMetadata)&&(identical(other.rotationDegrees, rotationDegrees) || other.rotationDegrees == rotationDegrees)&&(identical(other.cropRect, cropRect) || other.cropRect == cropRect)&&(identical(other.targetPaperSize, targetPaperSize) || other.targetPaperSize == targetPaperSize)&&(identical(other.isBlackAndWhite, isBlackAndWhite) || other.isBlackAndWhite == isBlackAndWhite)&&(identical(other.gridConfig, gridConfig) || other.gridConfig == gridConfig)&&(identical(other.keepScreenAwake, keepScreenAwake) || other.keepScreenAwake == keepScreenAwake));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sourcePath,sourceMetadata,rotationDegrees,cropRect,targetPaperSize,isBlackAndWhite,gridConfig,keepScreenAwake);
}

@override
String toString() {
    return 'EditState(sourcePath: $sourcePath, sourceMetadata: $sourceMetadata, rotationDegrees: $rotationDegrees, cropRect: $cropRect, targetPaperSize: $targetPaperSize, isBlackAndWhite: $isBlackAndWhite, gridConfig: $gridConfig, keepScreenAwake: $keepScreenAwake)';
}


}

/// @nodoc
abstract mixin class _$EditStateCopyWith<$Res> implements $EditStateCopyWith<$Res> {
  factory _$EditStateCopyWith(_EditState value, $Res Function(_EditState) _then) = __$EditStateCopyWithImpl;
@override @useResult
$Res call({
 String? sourcePath, SourceMetadata? sourceMetadata, double rotationDegrees, NormalizedRect cropRect, PaperSizeConfig targetPaperSize, bool isBlackAndWhite, GridConfig gridConfig, bool keepScreenAwake
});


@override $SourceMetadataCopyWith<$Res>? get sourceMetadata;@override $NormalizedRectCopyWith<$Res> get cropRect;@override $PaperSizeConfigCopyWith<$Res> get targetPaperSize;@override $GridConfigCopyWith<$Res> get gridConfig;

}
/// @nodoc
class __$EditStateCopyWithImpl<$Res>
    implements _$EditStateCopyWith<$Res> {
  __$EditStateCopyWithImpl(this._self, this._then);

  final _EditState _self;
  final $Res Function(_EditState) _then;

/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sourcePath = freezed,Object? sourceMetadata = freezed,Object? rotationDegrees = null,Object? cropRect = null,Object? targetPaperSize = null,Object? isBlackAndWhite = null,Object? gridConfig = null,Object? keepScreenAwake = null,}) {
  return _then(_EditState(
sourcePath: freezed == sourcePath ? _self.sourcePath : sourcePath // ignore: cast_nullable_to_non_nullable
as String?,sourceMetadata: freezed == sourceMetadata ? _self.sourceMetadata : sourceMetadata // ignore: cast_nullable_to_non_nullable
as SourceMetadata?,rotationDegrees: null == rotationDegrees ? _self.rotationDegrees : rotationDegrees // ignore: cast_nullable_to_non_nullable
as double,cropRect: null == cropRect ? _self.cropRect : cropRect // ignore: cast_nullable_to_non_nullable
as NormalizedRect,targetPaperSize: null == targetPaperSize ? _self.targetPaperSize : targetPaperSize // ignore: cast_nullable_to_non_nullable
as PaperSizeConfig,isBlackAndWhite: null == isBlackAndWhite ? _self.isBlackAndWhite : isBlackAndWhite // ignore: cast_nullable_to_non_nullable
as bool,gridConfig: null == gridConfig ? _self.gridConfig : gridConfig // ignore: cast_nullable_to_non_nullable
as GridConfig,keepScreenAwake: null == keepScreenAwake ? _self.keepScreenAwake : keepScreenAwake // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SourceMetadataCopyWith<$Res>? get sourceMetadata {
    if (_self.sourceMetadata == null) {
    return null;
  }

  return $SourceMetadataCopyWith<$Res>(_self.sourceMetadata!, (value) {
    return _then(_self.copyWith(sourceMetadata: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NormalizedRectCopyWith<$Res> get cropRect {
  
  return $NormalizedRectCopyWith<$Res>(_self.cropRect, (value) {
    return _then(_self.copyWith(cropRect: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaperSizeConfigCopyWith<$Res> get targetPaperSize {
  
  return $PaperSizeConfigCopyWith<$Res>(_self.targetPaperSize, (value) {
    return _then(_self.copyWith(targetPaperSize: value));
  });
}/// Create a copy of EditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GridConfigCopyWith<$Res> get gridConfig {
  
  return $GridConfigCopyWith<$Res>(_self.gridConfig, (value) {
    return _then(_self.copyWith(gridConfig: value));
  });
}
}

// dart format on
