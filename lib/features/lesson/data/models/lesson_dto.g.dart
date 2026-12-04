// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LessonDto _$LessonDtoFromJson(Map<String, dynamic> json) => _LessonDto(
  lesson: LessonSummaryDto.fromJson(json['lesson'] as Map<String, dynamic>),
  exercises: (json['exercises'] as List<dynamic>)
      .map((e) => ExerciseDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  signs:
      (json['signs'] as List<dynamic>?)
          ?.map((e) => SignDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$LessonDtoToJson(_LessonDto instance) =>
    <String, dynamic>{
      'lesson': instance.lesson,
      'exercises': instance.exercises,
      'signs': instance.signs,
    };

WatchExerciseDto _$WatchExerciseDtoFromJson(Map<String, dynamic> json) =>
    WatchExerciseDto(
      signId: json['signId'] as String,
      signSlug: json['signSlug'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      tip: json['tip'] as String,
      verified: json['verified'] as bool? ?? false,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$WatchExerciseDtoToJson(WatchExerciseDto instance) =>
    <String, dynamic>{
      'signId': instance.signId,
      'signSlug': instance.signSlug,
      'title': instance.title,
      'description': instance.description,
      'tip': instance.tip,
      'verified': instance.verified,
      'type': instance.$type,
    };

RecogniseExerciseDto _$RecogniseExerciseDtoFromJson(
  Map<String, dynamic> json,
) => RecogniseExerciseDto(
  signId: json['signId'] as String,
  signSlug: json['signSlug'] as String?,
  options: (json['options'] as List<dynamic>).map((e) => e as String).toList(),
  answerIndex: (json['answerIndex'] as num).toInt(),
  optionSlugs:
      (json['optionSlugs'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  $type: json['type'] as String?,
);

Map<String, dynamic> _$RecogniseExerciseDtoToJson(
  RecogniseExerciseDto instance,
) => <String, dynamic>{
  'signId': instance.signId,
  'signSlug': instance.signSlug,
  'options': instance.options,
  'answerIndex': instance.answerIndex,
  'optionSlugs': instance.optionSlugs,
  'type': instance.$type,
};

PickSignExerciseDto _$PickSignExerciseDtoFromJson(Map<String, dynamic> json) =>
    PickSignExerciseDto(
      signId: json['signId'] as String,
      signSlug: json['signSlug'] as String?,
      meaning: json['meaning'] as String,
      answerIndex: (json['answerIndex'] as num).toInt(),
      optionCount: (json['optionCount'] as num?)?.toInt() ?? 4,
      optionSlugs:
          (json['optionSlugs'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$PickSignExerciseDtoToJson(
  PickSignExerciseDto instance,
) => <String, dynamic>{
  'signId': instance.signId,
  'signSlug': instance.signSlug,
  'meaning': instance.meaning,
  'answerIndex': instance.answerIndex,
  'optionCount': instance.optionCount,
  'optionSlugs': instance.optionSlugs,
  'type': instance.$type,
};

MatchPairsExerciseDto _$MatchPairsExerciseDtoFromJson(
  Map<String, dynamic> json,
) => MatchPairsExerciseDto(
  signId: json['signId'] as String,
  signSlug: json['signSlug'] as String?,
  words: (json['words'] as List<dynamic>).map((e) => e as String).toList(),
  videoOrder: (json['videoOrder'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  optionSlugs:
      (json['optionSlugs'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  $type: json['type'] as String?,
);

Map<String, dynamic> _$MatchPairsExerciseDtoToJson(
  MatchPairsExerciseDto instance,
) => <String, dynamic>{
  'signId': instance.signId,
  'signSlug': instance.signSlug,
  'words': instance.words,
  'videoOrder': instance.videoOrder,
  'optionSlugs': instance.optionSlugs,
  'type': instance.$type,
};

BalloonPopExerciseDto _$BalloonPopExerciseDtoFromJson(
  Map<String, dynamic> json,
) => BalloonPopExerciseDto(
  signId: json['signId'] as String,
  signSlug: json['signSlug'] as String?,
  letters: (json['letters'] as List<dynamic>)
      .map((e) => BalloonLetterDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
  maxEscapes: (json['maxEscapes'] as num?)?.toInt() ?? 3,
  passPops: (json['passPops'] as num?)?.toInt() ?? 8,
  fallback: ExerciseDto.fromJson(json['fallback'] as Map<String, dynamic>),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$BalloonPopExerciseDtoToJson(
  BalloonPopExerciseDto instance,
) => <String, dynamic>{
  'signId': instance.signId,
  'signSlug': instance.signSlug,
  'letters': instance.letters,
  'durationSeconds': instance.durationSeconds,
  'maxEscapes': instance.maxEscapes,
  'passPops': instance.passPops,
  'fallback': instance.fallback,
  'type': instance.$type,
};

FingerspellExerciseDto _$FingerspellExerciseDtoFromJson(
  Map<String, dynamic> json,
) => FingerspellExerciseDto(
  signId: json['signId'] as String,
  signSlug: json['signSlug'] as String?,
  letters: (json['letters'] as List<dynamic>).map((e) => e as String).toList(),
  meaning: json['meaning'] as String,
  fallback: ExerciseDto.fromJson(json['fallback'] as Map<String, dynamic>),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$FingerspellExerciseDtoToJson(
  FingerspellExerciseDto instance,
) => <String, dynamic>{
  'signId': instance.signId,
  'signSlug': instance.signSlug,
  'letters': instance.letters,
  'meaning': instance.meaning,
  'fallback': instance.fallback,
  'type': instance.$type,
};

_BalloonLetterDto _$BalloonLetterDtoFromJson(Map<String, dynamic> json) =>
    _BalloonLetterDto(
      slug: json['slug'] as String,
      glyph: json['glyph'] as String,
      method: json['method'] as String? ?? 'classifier',
    );

Map<String, dynamic> _$BalloonLetterDtoToJson(_BalloonLetterDto instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'glyph': instance.glyph,
      'method': instance.method,
    };
