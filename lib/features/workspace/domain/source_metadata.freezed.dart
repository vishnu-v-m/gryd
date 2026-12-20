// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'source_metadata.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SourceMetadata {

 int get width; int get height; String get format; int get exifOrientation; int get byteSize; String? get colorSpace; String? get fileName;
/// Create a copy of SourceMetadata
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceMetadataCopyWith<SourceMetadata> get copyWith => _$SourceMetadataCopyWithImpl<SourceMetadata>(this as SourceMetadata, _$identity);

  /// Serializes this SourceMetadata to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SourceMetadata;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceMetadata&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.exifOrientation, _this.exifOrientation) || other.exifOrientation == _this.exifOrientation)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize)&&(identical(other.colorSpace, _this.colorSpace) || other.colorSpace == _this.colorSpace)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SourceMetadata;
  return Object.hash(runtimeType,_this.width,_this.height,_this.format,_this.exifOrientation,_this.byteSize,_this.colorSpace,_this.fileName);
}

@override
String toString() {
  final _this = this as SourceMetadata;
  return 'SourceMetadata(width: ${_this.width}, height: ${_this.height}, format: ${_this.format}, exifOrientation: ${_this.exifOrientation}, byteSize: ${_this.byteSize}, colorSpace: ${_this.colorSpace}, fileName: ${_this.fileName})';
}


}

/// @nodoc
abstract mixin class $SourceMetadataCopyWith<$Res>  {
  factory $SourceMetadataCopyWith(SourceMetadata value, $Res Function(SourceMetadata) _then) = _$SourceMetadataCopyWithImpl;
@useResult
$Res call({
 int width, int height, String format, int exifOrientation, int byteSize, String? colorSpace, String? fileName
});




}
/// @nodoc
class _$SourceMetadataCopyWithImpl<$Res>
    implements $SourceMetadataCopyWith<$Res> {
  _$SourceMetadataCopyWithImpl(this._self, this._then);

  final SourceMetadata _self;
  final $Res Function(SourceMetadata) _then;

/// Create a copy of SourceMetadata
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? format = null,Object? exifOrientation = null,Object? byteSize = null,Object? colorSpace = freezed,Object? fileName = freezed,}) {
  return _then(SourceMetadata(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,exifOrientation: null == exifOrientation ? _self.exifOrientation : exifOrientation // ignore: cast_nullable_to_non_nullable
as int,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,colorSpace: freezed == colorSpace ? _self.colorSpace : colorSpace // ignore: cast_nullable_to_non_nullable
as String?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SourceMetadata].
extension SourceMetadataPatterns on SourceMetadata {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SourceMetadata value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SourceMetadata() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SourceMetadata value)  $default,){
final _that = this;
switch (_that) {
case _SourceMetadata():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SourceMetadata value)?  $default,){
final _that = this;
switch (_that) {
case _SourceMetadata() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int width,  int height,  String format,  int exifOrientation,  int byteSize,  String? colorSpace,  String? fileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SourceMetadata() when $default != null:
return $default(_that.width,_that.height,_that.format,_that.exifOrientation,_that.byteSize,_that.colorSpace,_that.fileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int width,  int height,  String format,  int exifOrientation,  int byteSize,  String? colorSpace,  String? fileName)  $default,) {final _that = this;
switch (_that) {
case _SourceMetadata():
return $default(_that.width,_that.height,_that.format,_that.exifOrientation,_that.byteSize,_that.colorSpace,_that.fileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int width,  int height,  String format,  int exifOrientation,  int byteSize,  String? colorSpace,  String? fileName)?  $default,) {final _that = this;
switch (_that) {
case _SourceMetadata() when $default != null:
return $default(_that.width,_that.height,_that.format,_that.exifOrientation,_that.byteSize,_that.colorSpace,_that.fileName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SourceMetadata extends SourceMetadata {
  const _SourceMetadata({required this.width, required this.height, required this.format, this.exifOrientation = 1, required this.byteSize, this.colorSpace, this.fileName}): super._();
  factory _SourceMetadata.fromJson(Map<String, dynamic> json) => _$SourceMetadataFromJson(json);

@override final  int width;
@override final  int height;
@override final  String format;
@override@JsonKey() final  int exifOrientation;
@override final  int byteSize;
@override final  String? colorSpace;
@override final  String? fileName;

/// Create a copy of SourceMetadata
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceMetadataCopyWith<_SourceMetadata> get copyWith => __$SourceMetadataCopyWithImpl<_SourceMetadata>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SourceMetadataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceMetadata&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.format, format) || other.format == format)&&(identical(other.exifOrientation, exifOrientation) || other.exifOrientation == exifOrientation)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize)&&(identical(other.colorSpace, colorSpace) || other.colorSpace == colorSpace)&&(identical(other.fileName, fileName) || other.fileName == fileName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,width,height,format,exifOrientation,byteSize,colorSpace,fileName);
}

@override
String toString() {
    return 'SourceMetadata(width: $width, height: $height, format: $format, exifOrientation: $exifOrientation, byteSize: $byteSize, colorSpace: $colorSpace, fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class _$SourceMetadataCopyWith<$Res> implements $SourceMetadataCopyWith<$Res> {
  factory _$SourceMetadataCopyWith(_SourceMetadata value, $Res Function(_SourceMetadata) _then) = __$SourceMetadataCopyWithImpl;
@override @useResult
$Res call({
 int width, int height, String format, int exifOrientation, int byteSize, String? colorSpace, String? fileName
});




}
/// @nodoc
class __$SourceMetadataCopyWithImpl<$Res>
    implements _$SourceMetadataCopyWith<$Res> {
  __$SourceMetadataCopyWithImpl(this._self, this._then);

  final _SourceMetadata _self;
  final $Res Function(_SourceMetadata) _then;

/// Create a copy of SourceMetadata
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? format = null,Object? exifOrientation = null,Object? byteSize = null,Object? colorSpace = freezed,Object? fileName = freezed,}) {
  return _then(_SourceMetadata(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,exifOrientation: null == exifOrientation ? _self.exifOrientation : exifOrientation // ignore: cast_nullable_to_non_nullable
as int,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,colorSpace: freezed == colorSpace ? _self.colorSpace : colorSpace // ignore: cast_nullable_to_non_nullable
as String?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$NormalizedRect {

 double get left; double get top; double get right; double get bottom;
/// Create a copy of NormalizedRect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NormalizedRectCopyWith<NormalizedRect> get copyWith => _$NormalizedRectCopyWithImpl<NormalizedRect>(this as NormalizedRect, _$identity);

  /// Serializes this NormalizedRect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NormalizedRect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NormalizedRect&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.top, _this.top) || other.top == _this.top)&&(identical(other.right, _this.right) || other.right == _this.right)&&(identical(other.bottom, _this.bottom) || other.bottom == _this.bottom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NormalizedRect;
  return Object.hash(runtimeType,_this.left,_this.top,_this.right,_this.bottom);
}

@override
String toString() {
  final _this = this as NormalizedRect;
  return 'NormalizedRect(left: ${_this.left}, top: ${_this.top}, right: ${_this.right}, bottom: ${_this.bottom})';
}


}

/// @nodoc
abstract mixin class $NormalizedRectCopyWith<$Res>  {
  factory $NormalizedRectCopyWith(NormalizedRect value, $Res Function(NormalizedRect) _then) = _$NormalizedRectCopyWithImpl;
@useResult
$Res call({
 double left, double top, double right, double bottom
});




}
/// @nodoc
class _$NormalizedRectCopyWithImpl<$Res>
    implements $NormalizedRectCopyWith<$Res> {
  _$NormalizedRectCopyWithImpl(this._self, this._then);

  final NormalizedRect _self;
  final $Res Function(NormalizedRect) _then;

/// Create a copy of NormalizedRect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? left = null,Object? top = null,Object? right = null,Object? bottom = null,}) {
  return _then(NormalizedRect(
left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,right: null == right ? _self.right : right // ignore: cast_nullable_to_non_nullable
as double,bottom: null == bottom ? _self.bottom : bottom // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [NormalizedRect].
extension NormalizedRectPatterns on NormalizedRect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NormalizedRect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NormalizedRect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NormalizedRect value)  $default,){
final _that = this;
switch (_that) {
case _NormalizedRect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NormalizedRect value)?  $default,){
final _that = this;
switch (_that) {
case _NormalizedRect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double left,  double top,  double right,  double bottom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NormalizedRect() when $default != null:
return $default(_that.left,_that.top,_that.right,_that.bottom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double left,  double top,  double right,  double bottom)  $default,) {final _that = this;
switch (_that) {
case _NormalizedRect():
return $default(_that.left,_that.top,_that.right,_that.bottom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double left,  double top,  double right,  double bottom)?  $default,) {final _that = this;
switch (_that) {
case _NormalizedRect() when $default != null:
return $default(_that.left,_that.top,_that.right,_that.bottom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NormalizedRect extends NormalizedRect {
  const _NormalizedRect({this.left = 0.0, this.top = 0.0, this.right = 1.0, this.bottom = 1.0}): super._();
  factory _NormalizedRect.fromJson(Map<String, dynamic> json) => _$NormalizedRectFromJson(json);

@override@JsonKey() final  double left;
@override@JsonKey() final  double top;
@override@JsonKey() final  double right;
@override@JsonKey() final  double bottom;

/// Create a copy of NormalizedRect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NormalizedRectCopyWith<_NormalizedRect> get copyWith => __$NormalizedRectCopyWithImpl<_NormalizedRect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NormalizedRectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NormalizedRect&&(identical(other.left, left) || other.left == left)&&(identical(other.top, top) || other.top == top)&&(identical(other.right, right) || other.right == right)&&(identical(other.bottom, bottom) || other.bottom == bottom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,left,top,right,bottom);
}

@override
String toString() {
    return 'NormalizedRect(left: $left, top: $top, right: $right, bottom: $bottom)';
}


}

/// @nodoc
abstract mixin class _$NormalizedRectCopyWith<$Res> implements $NormalizedRectCopyWith<$Res> {
  factory _$NormalizedRectCopyWith(_NormalizedRect value, $Res Function(_NormalizedRect) _then) = __$NormalizedRectCopyWithImpl;
@override @useResult
$Res call({
 double left, double top, double right, double bottom
});




}
/// @nodoc
class __$NormalizedRectCopyWithImpl<$Res>
    implements _$NormalizedRectCopyWith<$Res> {
  __$NormalizedRectCopyWithImpl(this._self, this._then);

  final _NormalizedRect _self;
  final $Res Function(_NormalizedRect) _then;

/// Create a copy of NormalizedRect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? left = null,Object? top = null,Object? right = null,Object? bottom = null,}) {
  return _then(_NormalizedRect(
left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,right: null == right ? _self.right : right // ignore: cast_nullable_to_non_nullable
as double,bottom: null == bottom ? _self.bottom : bottom // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
