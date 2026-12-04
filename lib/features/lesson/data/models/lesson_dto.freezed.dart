// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lesson_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LessonDto {

 LessonSummaryDto get lesson; List<ExerciseDto> get exercises; List<SignDto> get signs;
/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LessonDtoCopyWith<LessonDto> get copyWith => _$LessonDtoCopyWithImpl<LessonDto>(this as LessonDto, _$identity);

  /// Serializes this LessonDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LessonDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LessonDto&&(identical(other.lesson, _this.lesson) || other.lesson == _this.lesson)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&const DeepCollectionEquality().equals(other.signs, _this.signs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LessonDto;
  return Object.hash(runtimeType,_this.lesson,const DeepCollectionEquality().hash(_this.exercises),const DeepCollectionEquality().hash(_this.signs));
}

@override
String toString() {
  final _this = this as LessonDto;
  return 'LessonDto(lesson: ${_this.lesson}, exercises: ${_this.exercises}, signs: ${_this.signs})';
}


}

/// @nodoc
abstract mixin class $LessonDtoCopyWith<$Res>  {
  factory $LessonDtoCopyWith(LessonDto value, $Res Function(LessonDto) _then) = _$LessonDtoCopyWithImpl;
@useResult
$Res call({
 LessonSummaryDto lesson, List<ExerciseDto> exercises, List<SignDto> signs
});


$LessonSummaryDtoCopyWith<$Res> get lesson;

}
/// @nodoc
class _$LessonDtoCopyWithImpl<$Res>
    implements $LessonDtoCopyWith<$Res> {
  _$LessonDtoCopyWithImpl(this._self, this._then);

  final LessonDto _self;
  final $Res Function(LessonDto) _then;

/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lesson = null,Object? exercises = null,Object? signs = null,}) {
  return _then(LessonDto(
lesson: null == lesson ? _self.lesson : lesson // ignore: cast_nullable_to_non_nullable
as LessonSummaryDto,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ExerciseDto>,signs: null == signs ? _self.signs : signs // ignore: cast_nullable_to_non_nullable
as List<SignDto>,
  ));
}
/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LessonSummaryDtoCopyWith<$Res> get lesson {
  
  return $LessonSummaryDtoCopyWith<$Res>(_self.lesson, (value) {
    return _then(_self.copyWith(lesson: value));
  });
}
}


/// Adds pattern-matching-related methods to [LessonDto].
extension LessonDtoPatterns on LessonDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LessonDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LessonDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LessonDto value)  $default,){
final _that = this;
switch (_that) {
case _LessonDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LessonDto value)?  $default,){
final _that = this;
switch (_that) {
case _LessonDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LessonSummaryDto lesson,  List<ExerciseDto> exercises,  List<SignDto> signs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LessonDto() when $default != null:
return $default(_that.lesson,_that.exercises,_that.signs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LessonSummaryDto lesson,  List<ExerciseDto> exercises,  List<SignDto> signs)  $default,) {final _that = this;
switch (_that) {
case _LessonDto():
return $default(_that.lesson,_that.exercises,_that.signs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LessonSummaryDto lesson,  List<ExerciseDto> exercises,  List<SignDto> signs)?  $default,) {final _that = this;
switch (_that) {
case _LessonDto() when $default != null:
return $default(_that.lesson,_that.exercises,_that.signs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LessonDto extends LessonDto {
  const _LessonDto({required this.lesson, required  List<ExerciseDto> exercises,  List<SignDto> signs = const []}): _exercises = exercises,_signs = signs,super._();
  factory _LessonDto.fromJson(Map<String, dynamic> json) => _$LessonDtoFromJson(json);

@override final  LessonSummaryDto lesson;
 final  List<ExerciseDto> _exercises;
@override List<ExerciseDto> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

 final  List<SignDto> _signs;
@override@JsonKey() List<SignDto> get signs {
  if (_signs is EqualUnmodifiableListView) return _signs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_signs);
}


/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LessonDtoCopyWith<_LessonDto> get copyWith => __$LessonDtoCopyWithImpl<_LessonDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LessonDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LessonDto&&(identical(other.lesson, lesson) || other.lesson == lesson)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&const DeepCollectionEquality().equals(other.signs, _signs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lesson,const DeepCollectionEquality().hash(_exercises),const DeepCollectionEquality().hash(_signs));
}

@override
String toString() {
    return 'LessonDto(lesson: $lesson, exercises: $exercises, signs: $signs)';
}


}

/// @nodoc
abstract mixin class _$LessonDtoCopyWith<$Res> implements $LessonDtoCopyWith<$Res> {
  factory _$LessonDtoCopyWith(_LessonDto value, $Res Function(_LessonDto) _then) = __$LessonDtoCopyWithImpl;
@override @useResult
$Res call({
 LessonSummaryDto lesson, List<ExerciseDto> exercises, List<SignDto> signs
});


@override $LessonSummaryDtoCopyWith<$Res> get lesson;

}
/// @nodoc
class __$LessonDtoCopyWithImpl<$Res>
    implements _$LessonDtoCopyWith<$Res> {
  __$LessonDtoCopyWithImpl(this._self, this._then);

  final _LessonDto _self;
  final $Res Function(_LessonDto) _then;

/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lesson = null,Object? exercises = null,Object? signs = null,}) {
  return _then(_LessonDto(
lesson: null == lesson ? _self.lesson : lesson // ignore: cast_nullable_to_non_nullable
as LessonSummaryDto,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ExerciseDto>,signs: null == signs ? _self._signs : signs // ignore: cast_nullable_to_non_nullable
as List<SignDto>,
  ));
}

/// Create a copy of LessonDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LessonSummaryDtoCopyWith<$Res> get lesson {
  
  return $LessonSummaryDtoCopyWith<$Res>(_self.lesson, (value) {
    return _then(_self.copyWith(lesson: value));
  });
}
}

ExerciseDto _$ExerciseDtoFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'watch':
          return WatchExerciseDto.fromJson(
            json
          );
                case 'recognise':
          return RecogniseExerciseDto.fromJson(
            json
          );
                case 'pickSign':
          return PickSignExerciseDto.fromJson(
            json
          );
                case 'matchPairs':
          return MatchPairsExerciseDto.fromJson(
            json
          );
                case 'balloonPop':
          return BalloonPopExerciseDto.fromJson(
            json
          );
                case 'fingerspell':
          return FingerspellExerciseDto.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'ExerciseDto',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$ExerciseDto {

 String get signId; String? get signSlug;
/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseDtoCopyWith<ExerciseDto> get copyWith => _$ExerciseDtoCopyWithImpl<ExerciseDto>(this as ExerciseDto, _$identity);

  /// Serializes this ExerciseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseDto&&(identical(other.signId, _this.signId) || other.signId == _this.signId)&&(identical(other.signSlug, _this.signSlug) || other.signSlug == _this.signSlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseDto;
  return Object.hash(runtimeType,_this.signId,_this.signSlug);
}

@override
String toString() {
  final _this = this as ExerciseDto;
  return 'ExerciseDto(signId: ${_this.signId}, signSlug: ${_this.signSlug})';
}


}

/// @nodoc
abstract mixin class $ExerciseDtoCopyWith<$Res>  {
  factory $ExerciseDtoCopyWith(ExerciseDto value, $Res Function(ExerciseDto) _then) = _$ExerciseDtoCopyWithImpl;
@useResult
$Res call({
 String signId, String? signSlug
});




}
/// @nodoc
class _$ExerciseDtoCopyWithImpl<$Res>
    implements $ExerciseDtoCopyWith<$Res> {
  _$ExerciseDtoCopyWithImpl(this._self, this._then);

  final ExerciseDto _self;
  final $Res Function(ExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? signId = null,Object? signSlug = freezed,}) {
  return _then(_self.copyWith(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseDto].
extension ExerciseDtoPatterns on ExerciseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WatchExerciseDto value)?  watch,TResult Function( RecogniseExerciseDto value)?  recognise,TResult Function( PickSignExerciseDto value)?  pickSign,TResult Function( MatchPairsExerciseDto value)?  matchPairs,TResult Function( BalloonPopExerciseDto value)?  balloonPop,TResult Function( FingerspellExerciseDto value)?  fingerspell,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WatchExerciseDto() when watch != null:
return watch(_that);case RecogniseExerciseDto() when recognise != null:
return recognise(_that);case PickSignExerciseDto() when pickSign != null:
return pickSign(_that);case MatchPairsExerciseDto() when matchPairs != null:
return matchPairs(_that);case BalloonPopExerciseDto() when balloonPop != null:
return balloonPop(_that);case FingerspellExerciseDto() when fingerspell != null:
return fingerspell(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WatchExerciseDto value)  watch,required TResult Function( RecogniseExerciseDto value)  recognise,required TResult Function( PickSignExerciseDto value)  pickSign,required TResult Function( MatchPairsExerciseDto value)  matchPairs,required TResult Function( BalloonPopExerciseDto value)  balloonPop,required TResult Function( FingerspellExerciseDto value)  fingerspell,}){
final _that = this;
switch (_that) {
case WatchExerciseDto():
return watch(_that);case RecogniseExerciseDto():
return recognise(_that);case PickSignExerciseDto():
return pickSign(_that);case MatchPairsExerciseDto():
return matchPairs(_that);case BalloonPopExerciseDto():
return balloonPop(_that);case FingerspellExerciseDto():
return fingerspell(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WatchExerciseDto value)?  watch,TResult? Function( RecogniseExerciseDto value)?  recognise,TResult? Function( PickSignExerciseDto value)?  pickSign,TResult? Function( MatchPairsExerciseDto value)?  matchPairs,TResult? Function( BalloonPopExerciseDto value)?  balloonPop,TResult? Function( FingerspellExerciseDto value)?  fingerspell,}){
final _that = this;
switch (_that) {
case WatchExerciseDto() when watch != null:
return watch(_that);case RecogniseExerciseDto() when recognise != null:
return recognise(_that);case PickSignExerciseDto() when pickSign != null:
return pickSign(_that);case MatchPairsExerciseDto() when matchPairs != null:
return matchPairs(_that);case BalloonPopExerciseDto() when balloonPop != null:
return balloonPop(_that);case FingerspellExerciseDto() when fingerspell != null:
return fingerspell(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String signId,  String? signSlug,  String title,  String? description,  String tip,  bool verified)?  watch,TResult Function( String signId,  String? signSlug,  List<String> options,  int answerIndex,  List<String> optionSlugs)?  recognise,TResult Function( String signId,  String? signSlug,  String meaning,  int answerIndex,  int optionCount,  List<String> optionSlugs)?  pickSign,TResult Function( String signId,  String? signSlug,  List<String> words,  List<int> videoOrder,  List<String> optionSlugs)?  matchPairs,TResult Function( String signId,  String? signSlug,  List<BalloonLetterDto> letters,  int durationSeconds,  int maxEscapes,  int passPops,  ExerciseDto fallback)?  balloonPop,TResult Function( String signId,  String? signSlug,  List<String> letters,  String meaning,  ExerciseDto fallback)?  fingerspell,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WatchExerciseDto() when watch != null:
return watch(_that.signId,_that.signSlug,_that.title,_that.description,_that.tip,_that.verified);case RecogniseExerciseDto() when recognise != null:
return recognise(_that.signId,_that.signSlug,_that.options,_that.answerIndex,_that.optionSlugs);case PickSignExerciseDto() when pickSign != null:
return pickSign(_that.signId,_that.signSlug,_that.meaning,_that.answerIndex,_that.optionCount,_that.optionSlugs);case MatchPairsExerciseDto() when matchPairs != null:
return matchPairs(_that.signId,_that.signSlug,_that.words,_that.videoOrder,_that.optionSlugs);case BalloonPopExerciseDto() when balloonPop != null:
return balloonPop(_that.signId,_that.signSlug,_that.letters,_that.durationSeconds,_that.maxEscapes,_that.passPops,_that.fallback);case FingerspellExerciseDto() when fingerspell != null:
return fingerspell(_that.signId,_that.signSlug,_that.letters,_that.meaning,_that.fallback);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String signId,  String? signSlug,  String title,  String? description,  String tip,  bool verified)  watch,required TResult Function( String signId,  String? signSlug,  List<String> options,  int answerIndex,  List<String> optionSlugs)  recognise,required TResult Function( String signId,  String? signSlug,  String meaning,  int answerIndex,  int optionCount,  List<String> optionSlugs)  pickSign,required TResult Function( String signId,  String? signSlug,  List<String> words,  List<int> videoOrder,  List<String> optionSlugs)  matchPairs,required TResult Function( String signId,  String? signSlug,  List<BalloonLetterDto> letters,  int durationSeconds,  int maxEscapes,  int passPops,  ExerciseDto fallback)  balloonPop,required TResult Function( String signId,  String? signSlug,  List<String> letters,  String meaning,  ExerciseDto fallback)  fingerspell,}) {final _that = this;
switch (_that) {
case WatchExerciseDto():
return watch(_that.signId,_that.signSlug,_that.title,_that.description,_that.tip,_that.verified);case RecogniseExerciseDto():
return recognise(_that.signId,_that.signSlug,_that.options,_that.answerIndex,_that.optionSlugs);case PickSignExerciseDto():
return pickSign(_that.signId,_that.signSlug,_that.meaning,_that.answerIndex,_that.optionCount,_that.optionSlugs);case MatchPairsExerciseDto():
return matchPairs(_that.signId,_that.signSlug,_that.words,_that.videoOrder,_that.optionSlugs);case BalloonPopExerciseDto():
return balloonPop(_that.signId,_that.signSlug,_that.letters,_that.durationSeconds,_that.maxEscapes,_that.passPops,_that.fallback);case FingerspellExerciseDto():
return fingerspell(_that.signId,_that.signSlug,_that.letters,_that.meaning,_that.fallback);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String signId,  String? signSlug,  String title,  String? description,  String tip,  bool verified)?  watch,TResult? Function( String signId,  String? signSlug,  List<String> options,  int answerIndex,  List<String> optionSlugs)?  recognise,TResult? Function( String signId,  String? signSlug,  String meaning,  int answerIndex,  int optionCount,  List<String> optionSlugs)?  pickSign,TResult? Function( String signId,  String? signSlug,  List<String> words,  List<int> videoOrder,  List<String> optionSlugs)?  matchPairs,TResult? Function( String signId,  String? signSlug,  List<BalloonLetterDto> letters,  int durationSeconds,  int maxEscapes,  int passPops,  ExerciseDto fallback)?  balloonPop,TResult? Function( String signId,  String? signSlug,  List<String> letters,  String meaning,  ExerciseDto fallback)?  fingerspell,}) {final _that = this;
switch (_that) {
case WatchExerciseDto() when watch != null:
return watch(_that.signId,_that.signSlug,_that.title,_that.description,_that.tip,_that.verified);case RecogniseExerciseDto() when recognise != null:
return recognise(_that.signId,_that.signSlug,_that.options,_that.answerIndex,_that.optionSlugs);case PickSignExerciseDto() when pickSign != null:
return pickSign(_that.signId,_that.signSlug,_that.meaning,_that.answerIndex,_that.optionCount,_that.optionSlugs);case MatchPairsExerciseDto() when matchPairs != null:
return matchPairs(_that.signId,_that.signSlug,_that.words,_that.videoOrder,_that.optionSlugs);case BalloonPopExerciseDto() when balloonPop != null:
return balloonPop(_that.signId,_that.signSlug,_that.letters,_that.durationSeconds,_that.maxEscapes,_that.passPops,_that.fallback);case FingerspellExerciseDto() when fingerspell != null:
return fingerspell(_that.signId,_that.signSlug,_that.letters,_that.meaning,_that.fallback);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class WatchExerciseDto extends ExerciseDto {
  const WatchExerciseDto({required this.signId, this.signSlug, required this.title, this.description, required this.tip, this.verified = false,  String? $type}): $type = $type ?? 'watch',super._();
  factory WatchExerciseDto.fromJson(Map<String, dynamic> json) => _$WatchExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  String title;
 final  String? description;
 final  String tip;
@JsonKey() final  bool verified;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchExerciseDtoCopyWith<WatchExerciseDto> get copyWith => _$WatchExerciseDtoCopyWithImpl<WatchExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WatchExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.tip, tip) || other.tip == tip)&&(identical(other.verified, verified) || other.verified == verified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,title,description,tip,verified);
}

@override
String toString() {
    return 'ExerciseDto.watch(signId: $signId, signSlug: $signSlug, title: $title, description: $description, tip: $tip, verified: $verified)';
}


}

/// @nodoc
abstract mixin class $WatchExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $WatchExerciseDtoCopyWith(WatchExerciseDto value, $Res Function(WatchExerciseDto) _then) = _$WatchExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, String title, String? description, String tip, bool verified
});




}
/// @nodoc
class _$WatchExerciseDtoCopyWithImpl<$Res>
    implements $WatchExerciseDtoCopyWith<$Res> {
  _$WatchExerciseDtoCopyWithImpl(this._self, this._then);

  final WatchExerciseDto _self;
  final $Res Function(WatchExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? title = null,Object? description = freezed,Object? tip = null,Object? verified = null,}) {
  return _then(WatchExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,tip: null == tip ? _self.tip : tip // ignore: cast_nullable_to_non_nullable
as String,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class RecogniseExerciseDto extends ExerciseDto {
  const RecogniseExerciseDto({required this.signId, this.signSlug, required  List<String> options, required this.answerIndex,  List<String> optionSlugs = const [],  String? $type}): _options = options,_optionSlugs = optionSlugs,$type = $type ?? 'recognise',super._();
  factory RecogniseExerciseDto.fromJson(Map<String, dynamic> json) => _$RecogniseExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  List<String> _options;
 List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

 final  int answerIndex;
 final  List<String> _optionSlugs;
@JsonKey() List<String> get optionSlugs {
  if (_optionSlugs is EqualUnmodifiableListView) return _optionSlugs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_optionSlugs);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecogniseExerciseDtoCopyWith<RecogniseExerciseDto> get copyWith => _$RecogniseExerciseDtoCopyWithImpl<RecogniseExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecogniseExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecogniseExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.answerIndex, answerIndex) || other.answerIndex == answerIndex)&&const DeepCollectionEquality().equals(other.optionSlugs, _optionSlugs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,const DeepCollectionEquality().hash(_options),answerIndex,const DeepCollectionEquality().hash(_optionSlugs));
}

@override
String toString() {
    return 'ExerciseDto.recognise(signId: $signId, signSlug: $signSlug, options: $options, answerIndex: $answerIndex, optionSlugs: $optionSlugs)';
}


}

/// @nodoc
abstract mixin class $RecogniseExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $RecogniseExerciseDtoCopyWith(RecogniseExerciseDto value, $Res Function(RecogniseExerciseDto) _then) = _$RecogniseExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, List<String> options, int answerIndex, List<String> optionSlugs
});




}
/// @nodoc
class _$RecogniseExerciseDtoCopyWithImpl<$Res>
    implements $RecogniseExerciseDtoCopyWith<$Res> {
  _$RecogniseExerciseDtoCopyWithImpl(this._self, this._then);

  final RecogniseExerciseDto _self;
  final $Res Function(RecogniseExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? options = null,Object? answerIndex = null,Object? optionSlugs = null,}) {
  return _then(RecogniseExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,answerIndex: null == answerIndex ? _self.answerIndex : answerIndex // ignore: cast_nullable_to_non_nullable
as int,optionSlugs: null == optionSlugs ? _self._optionSlugs : optionSlugs // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PickSignExerciseDto extends ExerciseDto {
  const PickSignExerciseDto({required this.signId, this.signSlug, required this.meaning, required this.answerIndex, this.optionCount = 4,  List<String> optionSlugs = const [],  String? $type}): _optionSlugs = optionSlugs,$type = $type ?? 'pickSign',super._();
  factory PickSignExerciseDto.fromJson(Map<String, dynamic> json) => _$PickSignExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  String meaning;
 final  int answerIndex;
@JsonKey() final  int optionCount;
 final  List<String> _optionSlugs;
@JsonKey() List<String> get optionSlugs {
  if (_optionSlugs is EqualUnmodifiableListView) return _optionSlugs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_optionSlugs);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickSignExerciseDtoCopyWith<PickSignExerciseDto> get copyWith => _$PickSignExerciseDtoCopyWithImpl<PickSignExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PickSignExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PickSignExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.answerIndex, answerIndex) || other.answerIndex == answerIndex)&&(identical(other.optionCount, optionCount) || other.optionCount == optionCount)&&const DeepCollectionEquality().equals(other.optionSlugs, _optionSlugs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,meaning,answerIndex,optionCount,const DeepCollectionEquality().hash(_optionSlugs));
}

@override
String toString() {
    return 'ExerciseDto.pickSign(signId: $signId, signSlug: $signSlug, meaning: $meaning, answerIndex: $answerIndex, optionCount: $optionCount, optionSlugs: $optionSlugs)';
}


}

/// @nodoc
abstract mixin class $PickSignExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $PickSignExerciseDtoCopyWith(PickSignExerciseDto value, $Res Function(PickSignExerciseDto) _then) = _$PickSignExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, String meaning, int answerIndex, int optionCount, List<String> optionSlugs
});




}
/// @nodoc
class _$PickSignExerciseDtoCopyWithImpl<$Res>
    implements $PickSignExerciseDtoCopyWith<$Res> {
  _$PickSignExerciseDtoCopyWithImpl(this._self, this._then);

  final PickSignExerciseDto _self;
  final $Res Function(PickSignExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? meaning = null,Object? answerIndex = null,Object? optionCount = null,Object? optionSlugs = null,}) {
  return _then(PickSignExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,answerIndex: null == answerIndex ? _self.answerIndex : answerIndex // ignore: cast_nullable_to_non_nullable
as int,optionCount: null == optionCount ? _self.optionCount : optionCount // ignore: cast_nullable_to_non_nullable
as int,optionSlugs: null == optionSlugs ? _self._optionSlugs : optionSlugs // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MatchPairsExerciseDto extends ExerciseDto {
  const MatchPairsExerciseDto({required this.signId, this.signSlug, required  List<String> words, required  List<int> videoOrder,  List<String> optionSlugs = const [],  String? $type}): _words = words,_videoOrder = videoOrder,_optionSlugs = optionSlugs,$type = $type ?? 'matchPairs',super._();
  factory MatchPairsExerciseDto.fromJson(Map<String, dynamic> json) => _$MatchPairsExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  List<String> _words;
 List<String> get words {
  if (_words is EqualUnmodifiableListView) return _words;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_words);
}

 final  List<int> _videoOrder;
 List<int> get videoOrder {
  if (_videoOrder is EqualUnmodifiableListView) return _videoOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_videoOrder);
}

 final  List<String> _optionSlugs;
@JsonKey() List<String> get optionSlugs {
  if (_optionSlugs is EqualUnmodifiableListView) return _optionSlugs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_optionSlugs);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchPairsExerciseDtoCopyWith<MatchPairsExerciseDto> get copyWith => _$MatchPairsExerciseDtoCopyWithImpl<MatchPairsExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchPairsExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchPairsExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&const DeepCollectionEquality().equals(other.words, _words)&&const DeepCollectionEquality().equals(other.videoOrder, _videoOrder)&&const DeepCollectionEquality().equals(other.optionSlugs, _optionSlugs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,const DeepCollectionEquality().hash(_words),const DeepCollectionEquality().hash(_videoOrder),const DeepCollectionEquality().hash(_optionSlugs));
}

@override
String toString() {
    return 'ExerciseDto.matchPairs(signId: $signId, signSlug: $signSlug, words: $words, videoOrder: $videoOrder, optionSlugs: $optionSlugs)';
}


}

/// @nodoc
abstract mixin class $MatchPairsExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $MatchPairsExerciseDtoCopyWith(MatchPairsExerciseDto value, $Res Function(MatchPairsExerciseDto) _then) = _$MatchPairsExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, List<String> words, List<int> videoOrder, List<String> optionSlugs
});




}
/// @nodoc
class _$MatchPairsExerciseDtoCopyWithImpl<$Res>
    implements $MatchPairsExerciseDtoCopyWith<$Res> {
  _$MatchPairsExerciseDtoCopyWithImpl(this._self, this._then);

  final MatchPairsExerciseDto _self;
  final $Res Function(MatchPairsExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? words = null,Object? videoOrder = null,Object? optionSlugs = null,}) {
  return _then(MatchPairsExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,words: null == words ? _self._words : words // ignore: cast_nullable_to_non_nullable
as List<String>,videoOrder: null == videoOrder ? _self._videoOrder : videoOrder // ignore: cast_nullable_to_non_nullable
as List<int>,optionSlugs: null == optionSlugs ? _self._optionSlugs : optionSlugs // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BalloonPopExerciseDto extends ExerciseDto {
  const BalloonPopExerciseDto({required this.signId, this.signSlug, required  List<BalloonLetterDto> letters, this.durationSeconds = 60, this.maxEscapes = 3, this.passPops = 8, required this.fallback,  String? $type}): _letters = letters,$type = $type ?? 'balloonPop',super._();
  factory BalloonPopExerciseDto.fromJson(Map<String, dynamic> json) => _$BalloonPopExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  List<BalloonLetterDto> _letters;
 List<BalloonLetterDto> get letters {
  if (_letters is EqualUnmodifiableListView) return _letters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_letters);
}

@JsonKey() final  int durationSeconds;
@JsonKey() final  int maxEscapes;
@JsonKey() final  int passPops;
 final  ExerciseDto fallback;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BalloonPopExerciseDtoCopyWith<BalloonPopExerciseDto> get copyWith => _$BalloonPopExerciseDtoCopyWithImpl<BalloonPopExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BalloonPopExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BalloonPopExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&const DeepCollectionEquality().equals(other.letters, _letters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.maxEscapes, maxEscapes) || other.maxEscapes == maxEscapes)&&(identical(other.passPops, passPops) || other.passPops == passPops)&&(identical(other.fallback, fallback) || other.fallback == fallback));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,const DeepCollectionEquality().hash(_letters),durationSeconds,maxEscapes,passPops,fallback);
}

@override
String toString() {
    return 'ExerciseDto.balloonPop(signId: $signId, signSlug: $signSlug, letters: $letters, durationSeconds: $durationSeconds, maxEscapes: $maxEscapes, passPops: $passPops, fallback: $fallback)';
}


}

/// @nodoc
abstract mixin class $BalloonPopExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $BalloonPopExerciseDtoCopyWith(BalloonPopExerciseDto value, $Res Function(BalloonPopExerciseDto) _then) = _$BalloonPopExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, List<BalloonLetterDto> letters, int durationSeconds, int maxEscapes, int passPops, ExerciseDto fallback
});


$ExerciseDtoCopyWith<$Res> get fallback;

}
/// @nodoc
class _$BalloonPopExerciseDtoCopyWithImpl<$Res>
    implements $BalloonPopExerciseDtoCopyWith<$Res> {
  _$BalloonPopExerciseDtoCopyWithImpl(this._self, this._then);

  final BalloonPopExerciseDto _self;
  final $Res Function(BalloonPopExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? letters = null,Object? durationSeconds = null,Object? maxEscapes = null,Object? passPops = null,Object? fallback = null,}) {
  return _then(BalloonPopExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,letters: null == letters ? _self._letters : letters // ignore: cast_nullable_to_non_nullable
as List<BalloonLetterDto>,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,maxEscapes: null == maxEscapes ? _self.maxEscapes : maxEscapes // ignore: cast_nullable_to_non_nullable
as int,passPops: null == passPops ? _self.passPops : passPops // ignore: cast_nullable_to_non_nullable
as int,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as ExerciseDto,
  ));
}

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExerciseDtoCopyWith<$Res> get fallback {
  
  return $ExerciseDtoCopyWith<$Res>(_self.fallback, (value) {
    return _then(_self.copyWith(fallback: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class FingerspellExerciseDto extends ExerciseDto {
  const FingerspellExerciseDto({required this.signId, this.signSlug, required  List<String> letters, required this.meaning, required this.fallback,  String? $type}): _letters = letters,$type = $type ?? 'fingerspell',super._();
  factory FingerspellExerciseDto.fromJson(Map<String, dynamic> json) => _$FingerspellExerciseDtoFromJson(json);

@override final  String signId;
@override final  String? signSlug;
 final  List<String> _letters;
 List<String> get letters {
  if (_letters is EqualUnmodifiableListView) return _letters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_letters);
}

 final  String meaning;
 final  ExerciseDto fallback;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FingerspellExerciseDtoCopyWith<FingerspellExerciseDto> get copyWith => _$FingerspellExerciseDtoCopyWithImpl<FingerspellExerciseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FingerspellExerciseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FingerspellExerciseDto&&(identical(other.signId, signId) || other.signId == signId)&&(identical(other.signSlug, signSlug) || other.signSlug == signSlug)&&const DeepCollectionEquality().equals(other.letters, _letters)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.fallback, fallback) || other.fallback == fallback));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signId,signSlug,const DeepCollectionEquality().hash(_letters),meaning,fallback);
}

@override
String toString() {
    return 'ExerciseDto.fingerspell(signId: $signId, signSlug: $signSlug, letters: $letters, meaning: $meaning, fallback: $fallback)';
}


}

/// @nodoc
abstract mixin class $FingerspellExerciseDtoCopyWith<$Res> implements $ExerciseDtoCopyWith<$Res> {
  factory $FingerspellExerciseDtoCopyWith(FingerspellExerciseDto value, $Res Function(FingerspellExerciseDto) _then) = _$FingerspellExerciseDtoCopyWithImpl;
@override @useResult
$Res call({
 String signId, String? signSlug, List<String> letters, String meaning, ExerciseDto fallback
});


$ExerciseDtoCopyWith<$Res> get fallback;

}
/// @nodoc
class _$FingerspellExerciseDtoCopyWithImpl<$Res>
    implements $FingerspellExerciseDtoCopyWith<$Res> {
  _$FingerspellExerciseDtoCopyWithImpl(this._self, this._then);

  final FingerspellExerciseDto _self;
  final $Res Function(FingerspellExerciseDto) _then;

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signId = null,Object? signSlug = freezed,Object? letters = null,Object? meaning = null,Object? fallback = null,}) {
  return _then(FingerspellExerciseDto(
signId: null == signId ? _self.signId : signId // ignore: cast_nullable_to_non_nullable
as String,signSlug: freezed == signSlug ? _self.signSlug : signSlug // ignore: cast_nullable_to_non_nullable
as String?,letters: null == letters ? _self._letters : letters // ignore: cast_nullable_to_non_nullable
as List<String>,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as ExerciseDto,
  ));
}

/// Create a copy of ExerciseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExerciseDtoCopyWith<$Res> get fallback {
  
  return $ExerciseDtoCopyWith<$Res>(_self.fallback, (value) {
    return _then(_self.copyWith(fallback: value));
  });
}
}


/// @nodoc
mixin _$BalloonLetterDto {

 String get slug; String get glyph; String get method;
/// Create a copy of BalloonLetterDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BalloonLetterDtoCopyWith<BalloonLetterDto> get copyWith => _$BalloonLetterDtoCopyWithImpl<BalloonLetterDto>(this as BalloonLetterDto, _$identity);

  /// Serializes this BalloonLetterDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BalloonLetterDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BalloonLetterDto&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.glyph, _this.glyph) || other.glyph == _this.glyph)&&(identical(other.method, _this.method) || other.method == _this.method));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BalloonLetterDto;
  return Object.hash(runtimeType,_this.slug,_this.glyph,_this.method);
}

@override
String toString() {
  final _this = this as BalloonLetterDto;
  return 'BalloonLetterDto(slug: ${_this.slug}, glyph: ${_this.glyph}, method: ${_this.method})';
}


}

/// @nodoc
abstract mixin class $BalloonLetterDtoCopyWith<$Res>  {
  factory $BalloonLetterDtoCopyWith(BalloonLetterDto value, $Res Function(BalloonLetterDto) _then) = _$BalloonLetterDtoCopyWithImpl;
@useResult
$Res call({
 String slug, String glyph, String method
});




}
/// @nodoc
class _$BalloonLetterDtoCopyWithImpl<$Res>
    implements $BalloonLetterDtoCopyWith<$Res> {
  _$BalloonLetterDtoCopyWithImpl(this._self, this._then);

  final BalloonLetterDto _self;
  final $Res Function(BalloonLetterDto) _then;

/// Create a copy of BalloonLetterDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? glyph = null,Object? method = null,}) {
  return _then(BalloonLetterDto(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,glyph: null == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BalloonLetterDto].
extension BalloonLetterDtoPatterns on BalloonLetterDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BalloonLetterDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BalloonLetterDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BalloonLetterDto value)  $default,){
final _that = this;
switch (_that) {
case _BalloonLetterDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BalloonLetterDto value)?  $default,){
final _that = this;
switch (_that) {
case _BalloonLetterDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String glyph,  String method)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BalloonLetterDto() when $default != null:
return $default(_that.slug,_that.glyph,_that.method);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String glyph,  String method)  $default,) {final _that = this;
switch (_that) {
case _BalloonLetterDto():
return $default(_that.slug,_that.glyph,_that.method);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String glyph,  String method)?  $default,) {final _that = this;
switch (_that) {
case _BalloonLetterDto() when $default != null:
return $default(_that.slug,_that.glyph,_that.method);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BalloonLetterDto extends BalloonLetterDto {
  const _BalloonLetterDto({required this.slug, required this.glyph, this.method = 'classifier'}): super._();
  factory _BalloonLetterDto.fromJson(Map<String, dynamic> json) => _$BalloonLetterDtoFromJson(json);

@override final  String slug;
@override final  String glyph;
@override@JsonKey() final  String method;

/// Create a copy of BalloonLetterDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BalloonLetterDtoCopyWith<_BalloonLetterDto> get copyWith => __$BalloonLetterDtoCopyWithImpl<_BalloonLetterDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BalloonLetterDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BalloonLetterDto&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.glyph, glyph) || other.glyph == glyph)&&(identical(other.method, method) || other.method == method));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,slug,glyph,method);
}

@override
String toString() {
    return 'BalloonLetterDto(slug: $slug, glyph: $glyph, method: $method)';
}


}

/// @nodoc
abstract mixin class _$BalloonLetterDtoCopyWith<$Res> implements $BalloonLetterDtoCopyWith<$Res> {
  factory _$BalloonLetterDtoCopyWith(_BalloonLetterDto value, $Res Function(_BalloonLetterDto) _then) = __$BalloonLetterDtoCopyWithImpl;
@override @useResult
$Res call({
 String slug, String glyph, String method
});




}
/// @nodoc
class __$BalloonLetterDtoCopyWithImpl<$Res>
    implements _$BalloonLetterDtoCopyWith<$Res> {
  __$BalloonLetterDtoCopyWithImpl(this._self, this._then);

  final _BalloonLetterDto _self;
  final $Res Function(_BalloonLetterDto) _then;

/// Create a copy of BalloonLetterDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? glyph = null,Object? method = null,}) {
  return _then(_BalloonLetterDto(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,glyph: null == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
