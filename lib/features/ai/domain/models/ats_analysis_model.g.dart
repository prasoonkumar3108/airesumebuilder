// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ats_analysis_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AtsAnalysisImpl _$$AtsAnalysisImplFromJson(Map<String, dynamic> json) =>
    _$AtsAnalysisImpl(
      score: (json['score'] as num?)?.toInt() ?? 0,
      missingKeywords:
          (json['missingKeywords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      suggestions:
          (json['suggestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      weakAreas:
          (json['weakAreas'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      strongAreas:
          (json['strongAreas'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$AtsAnalysisImplToJson(_$AtsAnalysisImpl instance) =>
    <String, dynamic>{
      'score': instance.score,
      'missingKeywords': instance.missingKeywords,
      'suggestions': instance.suggestions,
      'weakAreas': instance.weakAreas,
      'strongAreas': instance.strongAreas,
    };
