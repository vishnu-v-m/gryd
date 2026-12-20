// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportConfig {

 ExportFormat get format; int get jpegQuality; bool get includeGrid; bool get includeLabels; bool get saveToGallery;
/// Create a copy of ExportConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportConfigCopyWith<ExportConfig> get copyWith => _$ExportConfigCopyWithImpl<ExportConfig>(this as ExportConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportConfig&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.jpegQuality, _this.jpegQuality) || other.jpegQuality == _this.jpegQuality)&&(identical(other.includeGrid, _this.includeGrid) || other.includeGrid == _this.includeGrid)&&(identical(other.includeLabels, _this.includeLabels) || other.includeLabels == _this.includeLabels)&&(identical(other.saveToGallery, _this.saveToGallery) || other.saveToGallery == _this.saveToGallery));
}


@override
int get hashCode {
  final _this = this as ExportConfig;
  return Object.hash(runtimeType,_this.format,_this.jpegQuality,_this.includeGrid,_this.includeLabels,_this.saveToGallery);
}

@override
String toString() {
  final _this = this as ExportConfig;
  return 'ExportConfig(format: ${_this.format}, jpegQuality: ${_this.jpegQuality}, includeGrid: ${_this.includeGrid}, includeLabels: ${_this.includeLabels}, saveToGallery: ${_this.saveToGallery})';
}


}

/// @nodoc
abstract mixin class $ExportConfigCopyWith<$Res>  {
  factory $ExportConfigCopyWith(ExportConfig value, $Res Function(ExportConfig) _then) = _$ExportConfigCopyWithImpl;
@useResult
$Res call({
 ExportFormat format, int jpegQuality, bool includeGrid, bool includeLabels, bool saveToGallery
});




}
/// @nodoc
class _$ExportConfigCopyWithImpl<$Res>
    implements $ExportConfigCopyWith<$Res> {
  _$ExportConfigCopyWithImpl(this._self, this._then);

  final ExportConfig _self;
  final $Res Function(ExportConfig) _then;

/// Create a copy of ExportConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? jpegQuality = null,Object? includeGrid = null,Object? includeLabels = null,Object? saveToGallery = null,}) {
  return _then(ExportConfig(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,jpegQuality: null == jpegQuality ? _self.jpegQuality : jpegQuality // ignore: cast_nullable_to_non_nullable
as int,includeGrid: null == includeGrid ? _self.includeGrid : includeGrid // ignore: cast_nullable_to_non_nullable
as bool,includeLabels: null == includeLabels ? _self.includeLabels : includeLabels // ignore: cast_nullable_to_non_nullable
as bool,saveToGallery: null == saveToGallery ? _self.saveToGallery : saveToGallery // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportConfig].
extension ExportConfigPatterns on ExportConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportConfig value)  $default,){
final _that = this;
switch (_that) {
case _ExportConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ExportConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportFormat format,  int jpegQuality,  bool includeGrid,  bool includeLabels,  bool saveToGallery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportConfig() when $default != null:
return $default(_that.format,_that.jpegQuality,_that.includeGrid,_that.includeLabels,_that.saveToGallery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportFormat format,  int jpegQuality,  bool includeGrid,  bool includeLabels,  bool saveToGallery)  $default,) {final _that = this;
switch (_that) {
case _ExportConfig():
return $default(_that.format,_that.jpegQuality,_that.includeGrid,_that.includeLabels,_that.saveToGallery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportFormat format,  int jpegQuality,  bool includeGrid,  bool includeLabels,  bool saveToGallery)?  $default,) {final _that = this;
switch (_that) {
case _ExportConfig() when $default != null:
return $default(_that.format,_that.jpegQuality,_that.includeGrid,_that.includeLabels,_that.saveToGallery);case _:
  return null;

}
}

}

/// @nodoc


class _ExportConfig implements ExportConfig {
  const _ExportConfig({this.format = ExportFormat.png, this.jpegQuality = 98, this.includeGrid = true, this.includeLabels = true, this.saveToGallery = false});
  

@override@JsonKey() final  ExportFormat format;
@override@JsonKey() final  int jpegQuality;
@override@JsonKey() final  bool includeGrid;
@override@JsonKey() final  bool includeLabels;
@override@JsonKey() final  bool saveToGallery;

/// Create a copy of ExportConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportConfigCopyWith<_ExportConfig> get copyWith => __$ExportConfigCopyWithImpl<_ExportConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportConfig&&(identical(other.format, format) || other.format == format)&&(identical(other.jpegQuality, jpegQuality) || other.jpegQuality == jpegQuality)&&(identical(other.includeGrid, includeGrid) || other.includeGrid == includeGrid)&&(identical(other.includeLabels, includeLabels) || other.includeLabels == includeLabels)&&(identical(other.saveToGallery, saveToGallery) || other.saveToGallery == saveToGallery));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,jpegQuality,includeGrid,includeLabels,saveToGallery);
}

@override
String toString() {
    return 'ExportConfig(format: $format, jpegQuality: $jpegQuality, includeGrid: $includeGrid, includeLabels: $includeLabels, saveToGallery: $saveToGallery)';
}


}

/// @nodoc
abstract mixin class _$ExportConfigCopyWith<$Res> implements $ExportConfigCopyWith<$Res> {
  factory _$ExportConfigCopyWith(_ExportConfig value, $Res Function(_ExportConfig) _then) = __$ExportConfigCopyWithImpl;
@override @useResult
$Res call({
 ExportFormat format, int jpegQuality, bool includeGrid, bool includeLabels, bool saveToGallery
});




}
/// @nodoc
class __$ExportConfigCopyWithImpl<$Res>
    implements _$ExportConfigCopyWith<$Res> {
  __$ExportConfigCopyWithImpl(this._self, this._then);

  final _ExportConfig _self;
  final $Res Function(_ExportConfig) _then;

/// Create a copy of ExportConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? jpegQuality = null,Object? includeGrid = null,Object? includeLabels = null,Object? saveToGallery = null,}) {
  return _then(_ExportConfig(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,jpegQuality: null == jpegQuality ? _self.jpegQuality : jpegQuality // ignore: cast_nullable_to_non_nullable
as int,includeGrid: null == includeGrid ? _self.includeGrid : includeGrid // ignore: cast_nullable_to_non_nullable
as bool,includeLabels: null == includeLabels ? _self.includeLabels : includeLabels // ignore: cast_nullable_to_non_nullable
as bool,saveToGallery: null == saveToGallery ? _self.saveToGallery : saveToGallery // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ExportProgress {

 ExportStage get stage; double get fraction; String? get message; String? get outputPath; int? get outputBytes; int? get outputWidth; int? get outputHeight; String? get errorMessage;
/// Create a copy of ExportProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportProgressCopyWith<ExportProgress> get copyWith => _$ExportProgressCopyWithImpl<ExportProgress>(this as ExportProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportProgress&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.fraction, _this.fraction) || other.fraction == _this.fraction)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.outputPath, _this.outputPath) || other.outputPath == _this.outputPath)&&(identical(other.outputBytes, _this.outputBytes) || other.outputBytes == _this.outputBytes)&&(identical(other.outputWidth, _this.outputWidth) || other.outputWidth == _this.outputWidth)&&(identical(other.outputHeight, _this.outputHeight) || other.outputHeight == _this.outputHeight)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as ExportProgress;
  return Object.hash(runtimeType,_this.stage,_this.fraction,_this.message,_this.outputPath,_this.outputBytes,_this.outputWidth,_this.outputHeight,_this.errorMessage);
}

@override
String toString() {
  final _this = this as ExportProgress;
  return 'ExportProgress(stage: ${_this.stage}, fraction: ${_this.fraction}, message: ${_this.message}, outputPath: ${_this.outputPath}, outputBytes: ${_this.outputBytes}, outputWidth: ${_this.outputWidth}, outputHeight: ${_this.outputHeight}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $ExportProgressCopyWith<$Res>  {
  factory $ExportProgressCopyWith(ExportProgress value, $Res Function(ExportProgress) _then) = _$ExportProgressCopyWithImpl;
@useResult
$Res call({
 ExportStage stage, double fraction, String? message, String? outputPath, int? outputBytes, int? outputWidth, int? outputHeight, String? errorMessage
});




}
/// @nodoc
class _$ExportProgressCopyWithImpl<$Res>
    implements $ExportProgressCopyWith<$Res> {
  _$ExportProgressCopyWithImpl(this._self, this._then);

  final ExportProgress _self;
  final $Res Function(ExportProgress) _then;

/// Create a copy of ExportProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? fraction = null,Object? message = freezed,Object? outputPath = freezed,Object? outputBytes = freezed,Object? outputWidth = freezed,Object? outputHeight = freezed,Object? errorMessage = freezed,}) {
  return _then(ExportProgress(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ExportStage,fraction: null == fraction ? _self.fraction : fraction // ignore: cast_nullable_to_non_nullable
as double,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,outputPath: freezed == outputPath ? _self.outputPath : outputPath // ignore: cast_nullable_to_non_nullable
as String?,outputBytes: freezed == outputBytes ? _self.outputBytes : outputBytes // ignore: cast_nullable_to_non_nullable
as int?,outputWidth: freezed == outputWidth ? _self.outputWidth : outputWidth // ignore: cast_nullable_to_non_nullable
as int?,outputHeight: freezed == outputHeight ? _self.outputHeight : outputHeight // ignore: cast_nullable_to_non_nullable
as int?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportProgress].
extension ExportProgressPatterns on ExportProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportProgress value)  $default,){
final _that = this;
switch (_that) {
case _ExportProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportProgress value)?  $default,){
final _that = this;
switch (_that) {
case _ExportProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportStage stage,  double fraction,  String? message,  String? outputPath,  int? outputBytes,  int? outputWidth,  int? outputHeight,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportProgress() when $default != null:
return $default(_that.stage,_that.fraction,_that.message,_that.outputPath,_that.outputBytes,_that.outputWidth,_that.outputHeight,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportStage stage,  double fraction,  String? message,  String? outputPath,  int? outputBytes,  int? outputWidth,  int? outputHeight,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ExportProgress():
return $default(_that.stage,_that.fraction,_that.message,_that.outputPath,_that.outputBytes,_that.outputWidth,_that.outputHeight,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportStage stage,  double fraction,  String? message,  String? outputPath,  int? outputBytes,  int? outputWidth,  int? outputHeight,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ExportProgress() when $default != null:
return $default(_that.stage,_that.fraction,_that.message,_that.outputPath,_that.outputBytes,_that.outputWidth,_that.outputHeight,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ExportProgress extends ExportProgress {
  const _ExportProgress({this.stage = ExportStage.idle, this.fraction = 0.0, this.message, this.outputPath, this.outputBytes, this.outputWidth, this.outputHeight, this.errorMessage}): super._();
  

@override@JsonKey() final  ExportStage stage;
@override@JsonKey() final  double fraction;
@override final  String? message;
@override final  String? outputPath;
@override final  int? outputBytes;
@override final  int? outputWidth;
@override final  int? outputHeight;
@override final  String? errorMessage;

/// Create a copy of ExportProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportProgressCopyWith<_ExportProgress> get copyWith => __$ExportProgressCopyWithImpl<_ExportProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportProgress&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.fraction, fraction) || other.fraction == fraction)&&(identical(other.message, message) || other.message == message)&&(identical(other.outputPath, outputPath) || other.outputPath == outputPath)&&(identical(other.outputBytes, outputBytes) || other.outputBytes == outputBytes)&&(identical(other.outputWidth, outputWidth) || other.outputWidth == outputWidth)&&(identical(other.outputHeight, outputHeight) || other.outputHeight == outputHeight)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stage,fraction,message,outputPath,outputBytes,outputWidth,outputHeight,errorMessage);
}

@override
String toString() {
    return 'ExportProgress(stage: $stage, fraction: $fraction, message: $message, outputPath: $outputPath, outputBytes: $outputBytes, outputWidth: $outputWidth, outputHeight: $outputHeight, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ExportProgressCopyWith<$Res> implements $ExportProgressCopyWith<$Res> {
  factory _$ExportProgressCopyWith(_ExportProgress value, $Res Function(_ExportProgress) _then) = __$ExportProgressCopyWithImpl;
@override @useResult
$Res call({
 ExportStage stage, double fraction, String? message, String? outputPath, int? outputBytes, int? outputWidth, int? outputHeight, String? errorMessage
});




}
/// @nodoc
class __$ExportProgressCopyWithImpl<$Res>
    implements _$ExportProgressCopyWith<$Res> {
  __$ExportProgressCopyWithImpl(this._self, this._then);

  final _ExportProgress _self;
  final $Res Function(_ExportProgress) _then;

/// Create a copy of ExportProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? fraction = null,Object? message = freezed,Object? outputPath = freezed,Object? outputBytes = freezed,Object? outputWidth = freezed,Object? outputHeight = freezed,Object? errorMessage = freezed,}) {
  return _then(_ExportProgress(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ExportStage,fraction: null == fraction ? _self.fraction : fraction // ignore: cast_nullable_to_non_nullable
as double,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,outputPath: freezed == outputPath ? _self.outputPath : outputPath // ignore: cast_nullable_to_non_nullable
as String?,outputBytes: freezed == outputBytes ? _self.outputBytes : outputBytes // ignore: cast_nullable_to_non_nullable
as int?,outputWidth: freezed == outputWidth ? _self.outputWidth : outputWidth // ignore: cast_nullable_to_non_nullable
as int?,outputHeight: freezed == outputHeight ? _self.outputHeight : outputHeight // ignore: cast_nullable_to_non_nullable
as int?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
