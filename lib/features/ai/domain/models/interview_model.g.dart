// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interview_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InterviewQuestionImpl _$$InterviewQuestionImplFromJson(
  Map<String, dynamic> json,
) => _$InterviewQuestionImpl(
  question: json['question'] as String? ?? '',
  answer: json['answer'] as String? ?? '',
);

Map<String, dynamic> _$$InterviewQuestionImplToJson(
  _$InterviewQuestionImpl instance,
) => <String, dynamic>{
  'question': instance.question,
  'answer': instance.answer,
};

_$InterviewResponseImpl _$$InterviewResponseImplFromJson(
  Map<String, dynamic> json,
) => _$InterviewResponseImpl(
  questions:
      (json['questions'] as List<dynamic>?)
          ?.map((e) => InterviewQuestion.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$$InterviewResponseImplToJson(
  _$InterviewResponseImpl instance,
) => <String, dynamic>{'questions': instance.questions};
