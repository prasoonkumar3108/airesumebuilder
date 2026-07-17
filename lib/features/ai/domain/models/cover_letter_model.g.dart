// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cover_letter_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CoverLetterImpl _$$CoverLetterImplFromJson(Map<String, dynamic> json) =>
    _$CoverLetterImpl(
      id: json['id'] as String,
      resumeId: json['resumeId'] as String,
      companyName: json['companyName'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',
      recipientName: json['recipientName'] as String? ?? 'Hiring Manager',
      content: json['content'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$CoverLetterImplToJson(_$CoverLetterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'resumeId': instance.resumeId,
      'companyName': instance.companyName,
      'jobTitle': instance.jobTitle,
      'recipientName': instance.recipientName,
      'content': instance.content,
      'createdAt': instance.createdAt.toIso8601String(),
    };
