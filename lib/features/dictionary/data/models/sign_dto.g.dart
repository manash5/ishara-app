// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SignDto _$SignDtoFromJson(Map<String, dynamic> json) => _SignDto(
  id: json['id'] as String,
  slug: json['slug'] as String,
  kind: json['kind'] as String,
  category: json['category'] as String,
  meaningEn: json['meaningEn'] as String,
  letterGroup: json['letterGroup'] as String?,
  glyph: json['glyph'] as String?,
  meaningNe: json['meaningNe'] as String?,
  howTo: json['howTo'] as String?,
  recognitionMethod: json['recognitionMethod'] as String? ?? 'none',
  recognitionKey: json['recognitionKey'] as String?,
  verification: json['verification'] as String? ?? 'placeholder',
  attribution: json['attribution'] as String?,
  animationUrl: json['animationUrl'] as String?,
  posterUrl: json['posterUrl'] as String?,
  videoUrl: json['videoUrl'] as String?,
);

Map<String, dynamic> _$SignDtoToJson(_SignDto instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'kind': instance.kind,
  'category': instance.category,
  'meaningEn': instance.meaningEn,
  'letterGroup': instance.letterGroup,
  'glyph': instance.glyph,
  'meaningNe': instance.meaningNe,
  'howTo': instance.howTo,
  'recognitionMethod': instance.recognitionMethod,
  'recognitionKey': instance.recognitionKey,
  'verification': instance.verification,
  'attribution': instance.attribution,
  'animationUrl': instance.animationUrl,
  'posterUrl': instance.posterUrl,
  'videoUrl': instance.videoUrl,
};
