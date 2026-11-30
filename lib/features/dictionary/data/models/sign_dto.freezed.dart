// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SignDto {

 String get id; String get slug; String get kind; String get category; String get meaningEn; String? get letterGroup; String? get glyph; String? get meaningNe; String? get howTo; String get recognitionMethod; String? get recognitionKey; String get verification; String? get attribution; String? get animationUrl; String? get posterUrl; String? get videoUrl;
/// Create a copy of SignDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignDtoCopyWith<SignDto> get copyWith => _$SignDtoCopyWithImpl<SignDto>(this as SignDto, _$identity);

  /// Serializes this SignDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SignDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.meaningEn, _this.meaningEn) || other.meaningEn == _this.meaningEn)&&(identical(other.letterGroup, _this.letterGroup) || other.letterGroup == _this.letterGroup)&&(identical(other.glyph, _this.glyph) || other.glyph == _this.glyph)&&(identical(other.meaningNe, _this.meaningNe) || other.meaningNe == _this.meaningNe)&&(identical(other.howTo, _this.howTo) || other.howTo == _this.howTo)&&(identical(other.recognitionMethod, _this.recognitionMethod) || other.recognitionMethod == _this.recognitionMethod)&&(identical(other.recognitionKey, _this.recognitionKey) || other.recognitionKey == _this.recognitionKey)&&(identical(other.verification, _this.verification) || other.verification == _this.verification)&&(identical(other.attribution, _this.attribution) || other.attribution == _this.attribution)&&(identical(other.animationUrl, _this.animationUrl) || other.animationUrl == _this.animationUrl)&&(identical(other.posterUrl, _this.posterUrl) || other.posterUrl == _this.posterUrl)&&(identical(other.videoUrl, _this.videoUrl) || other.videoUrl == _this.videoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SignDto;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.kind,_this.category,_this.meaningEn,_this.letterGroup,_this.glyph,_this.meaningNe,_this.howTo,_this.recognitionMethod,_this.recognitionKey,_this.verification,_this.attribution,_this.animationUrl,_this.posterUrl,_this.videoUrl);
}

@override
String toString() {
  final _this = this as SignDto;
  return 'SignDto(id: ${_this.id}, slug: ${_this.slug}, kind: ${_this.kind}, category: ${_this.category}, meaningEn: ${_this.meaningEn}, letterGroup: ${_this.letterGroup}, glyph: ${_this.glyph}, meaningNe: ${_this.meaningNe}, howTo: ${_this.howTo}, recognitionMethod: ${_this.recognitionMethod}, recognitionKey: ${_this.recognitionKey}, verification: ${_this.verification}, attribution: ${_this.attribution}, animationUrl: ${_this.animationUrl}, posterUrl: ${_this.posterUrl}, videoUrl: ${_this.videoUrl})';
}


}

/// @nodoc
abstract mixin class $SignDtoCopyWith<$Res>  {
  factory $SignDtoCopyWith(SignDto value, $Res Function(SignDto) _then) = _$SignDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String kind, String category, String meaningEn, String? letterGroup, String? glyph, String? meaningNe, String? howTo, String recognitionMethod, String? recognitionKey, String verification, String? attribution, String? animationUrl, String? posterUrl, String? videoUrl
});




}
/// @nodoc
class _$SignDtoCopyWithImpl<$Res>
    implements $SignDtoCopyWith<$Res> {
  _$SignDtoCopyWithImpl(this._self, this._then);

  final SignDto _self;
  final $Res Function(SignDto) _then;

/// Create a copy of SignDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? kind = null,Object? category = null,Object? meaningEn = null,Object? letterGroup = freezed,Object? glyph = freezed,Object? meaningNe = freezed,Object? howTo = freezed,Object? recognitionMethod = null,Object? recognitionKey = freezed,Object? verification = null,Object? attribution = freezed,Object? animationUrl = freezed,Object? posterUrl = freezed,Object? videoUrl = freezed,}) {
  return _then(SignDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,meaningEn: null == meaningEn ? _self.meaningEn : meaningEn // ignore: cast_nullable_to_non_nullable
as String,letterGroup: freezed == letterGroup ? _self.letterGroup : letterGroup // ignore: cast_nullable_to_non_nullable
as String?,glyph: freezed == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as String?,meaningNe: freezed == meaningNe ? _self.meaningNe : meaningNe // ignore: cast_nullable_to_non_nullable
as String?,howTo: freezed == howTo ? _self.howTo : howTo // ignore: cast_nullable_to_non_nullable
as String?,recognitionMethod: null == recognitionMethod ? _self.recognitionMethod : recognitionMethod // ignore: cast_nullable_to_non_nullable
as String,recognitionKey: freezed == recognitionKey ? _self.recognitionKey : recognitionKey // ignore: cast_nullable_to_non_nullable
as String?,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as String,attribution: freezed == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,animationUrl: freezed == animationUrl ? _self.animationUrl : animationUrl // ignore: cast_nullable_to_non_nullable
as String?,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SignDto].
extension SignDtoPatterns on SignDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignDto value)  $default,){
final _that = this;
switch (_that) {
case _SignDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignDto value)?  $default,){
final _that = this;
switch (_that) {
case _SignDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String kind,  String category,  String meaningEn,  String? letterGroup,  String? glyph,  String? meaningNe,  String? howTo,  String recognitionMethod,  String? recognitionKey,  String verification,  String? attribution,  String? animationUrl,  String? posterUrl,  String? videoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignDto() when $default != null:
return $default(_that.id,_that.slug,_that.kind,_that.category,_that.meaningEn,_that.letterGroup,_that.glyph,_that.meaningNe,_that.howTo,_that.recognitionMethod,_that.recognitionKey,_that.verification,_that.attribution,_that.animationUrl,_that.posterUrl,_that.videoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String kind,  String category,  String meaningEn,  String? letterGroup,  String? glyph,  String? meaningNe,  String? howTo,  String recognitionMethod,  String? recognitionKey,  String verification,  String? attribution,  String? animationUrl,  String? posterUrl,  String? videoUrl)  $default,) {final _that = this;
switch (_that) {
case _SignDto():
return $default(_that.id,_that.slug,_that.kind,_that.category,_that.meaningEn,_that.letterGroup,_that.glyph,_that.meaningNe,_that.howTo,_that.recognitionMethod,_that.recognitionKey,_that.verification,_that.attribution,_that.animationUrl,_that.posterUrl,_that.videoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String kind,  String category,  String meaningEn,  String? letterGroup,  String? glyph,  String? meaningNe,  String? howTo,  String recognitionMethod,  String? recognitionKey,  String verification,  String? attribution,  String? animationUrl,  String? posterUrl,  String? videoUrl)?  $default,) {final _that = this;
switch (_that) {
case _SignDto() when $default != null:
return $default(_that.id,_that.slug,_that.kind,_that.category,_that.meaningEn,_that.letterGroup,_that.glyph,_that.meaningNe,_that.howTo,_that.recognitionMethod,_that.recognitionKey,_that.verification,_that.attribution,_that.animationUrl,_that.posterUrl,_that.videoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SignDto extends SignDto {
  const _SignDto({required this.id, required this.slug, required this.kind, required this.category, required this.meaningEn, this.letterGroup, this.glyph, this.meaningNe, this.howTo, this.recognitionMethod = 'none', this.recognitionKey, this.verification = 'placeholder', this.attribution, this.animationUrl, this.posterUrl, this.videoUrl}): super._();
  factory _SignDto.fromJson(Map<String, dynamic> json) => _$SignDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String kind;
@override final  String category;
@override final  String meaningEn;
@override final  String? letterGroup;
@override final  String? glyph;
@override final  String? meaningNe;
@override final  String? howTo;
@override@JsonKey() final  String recognitionMethod;
@override final  String? recognitionKey;
@override@JsonKey() final  String verification;
@override final  String? attribution;
@override final  String? animationUrl;
@override final  String? posterUrl;
@override final  String? videoUrl;

/// Create a copy of SignDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignDtoCopyWith<_SignDto> get copyWith => __$SignDtoCopyWithImpl<_SignDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SignDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.category, category) || other.category == category)&&(identical(other.meaningEn, meaningEn) || other.meaningEn == meaningEn)&&(identical(other.letterGroup, letterGroup) || other.letterGroup == letterGroup)&&(identical(other.glyph, glyph) || other.glyph == glyph)&&(identical(other.meaningNe, meaningNe) || other.meaningNe == meaningNe)&&(identical(other.howTo, howTo) || other.howTo == howTo)&&(identical(other.recognitionMethod, recognitionMethod) || other.recognitionMethod == recognitionMethod)&&(identical(other.recognitionKey, recognitionKey) || other.recognitionKey == recognitionKey)&&(identical(other.verification, verification) || other.verification == verification)&&(identical(other.attribution, attribution) || other.attribution == attribution)&&(identical(other.animationUrl, animationUrl) || other.animationUrl == animationUrl)&&(identical(other.posterUrl, posterUrl) || other.posterUrl == posterUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,kind,category,meaningEn,letterGroup,glyph,meaningNe,howTo,recognitionMethod,recognitionKey,verification,attribution,animationUrl,posterUrl,videoUrl);
}

@override
String toString() {
    return 'SignDto(id: $id, slug: $slug, kind: $kind, category: $category, meaningEn: $meaningEn, letterGroup: $letterGroup, glyph: $glyph, meaningNe: $meaningNe, howTo: $howTo, recognitionMethod: $recognitionMethod, recognitionKey: $recognitionKey, verification: $verification, attribution: $attribution, animationUrl: $animationUrl, posterUrl: $posterUrl, videoUrl: $videoUrl)';
}


}

/// @nodoc
abstract mixin class _$SignDtoCopyWith<$Res> implements $SignDtoCopyWith<$Res> {
  factory _$SignDtoCopyWith(_SignDto value, $Res Function(_SignDto) _then) = __$SignDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String kind, String category, String meaningEn, String? letterGroup, String? glyph, String? meaningNe, String? howTo, String recognitionMethod, String? recognitionKey, String verification, String? attribution, String? animationUrl, String? posterUrl, String? videoUrl
});




}
/// @nodoc
class __$SignDtoCopyWithImpl<$Res>
    implements _$SignDtoCopyWith<$Res> {
  __$SignDtoCopyWithImpl(this._self, this._then);

  final _SignDto _self;
  final $Res Function(_SignDto) _then;

/// Create a copy of SignDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? kind = null,Object? category = null,Object? meaningEn = null,Object? letterGroup = freezed,Object? glyph = freezed,Object? meaningNe = freezed,Object? howTo = freezed,Object? recognitionMethod = null,Object? recognitionKey = freezed,Object? verification = null,Object? attribution = freezed,Object? animationUrl = freezed,Object? posterUrl = freezed,Object? videoUrl = freezed,}) {
  return _then(_SignDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,meaningEn: null == meaningEn ? _self.meaningEn : meaningEn // ignore: cast_nullable_to_non_nullable
as String,letterGroup: freezed == letterGroup ? _self.letterGroup : letterGroup // ignore: cast_nullable_to_non_nullable
as String?,glyph: freezed == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as String?,meaningNe: freezed == meaningNe ? _self.meaningNe : meaningNe // ignore: cast_nullable_to_non_nullable
as String?,howTo: freezed == howTo ? _self.howTo : howTo // ignore: cast_nullable_to_non_nullable
as String?,recognitionMethod: null == recognitionMethod ? _self.recognitionMethod : recognitionMethod // ignore: cast_nullable_to_non_nullable
as String,recognitionKey: freezed == recognitionKey ? _self.recognitionKey : recognitionKey // ignore: cast_nullable_to_non_nullable
as String?,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as String,attribution: freezed == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,animationUrl: freezed == animationUrl ? _self.animationUrl : animationUrl // ignore: cast_nullable_to_non_nullable
as String?,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
