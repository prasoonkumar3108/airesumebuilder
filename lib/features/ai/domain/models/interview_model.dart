import 'package:freezed_annotation/freezed_annotation.dart';

part 'interview_model.freezed.dart';
part 'interview_model.g.dart';

@freezed
class InterviewQuestion with _$InterviewQuestion {
  const factory InterviewQuestion({
    @Default('') String question,
    @Default('') String answer,
  }) = _InterviewQuestion;

  factory InterviewQuestion.fromJson(Map<String, dynamic> json) => _$InterviewQuestionFromJson(json);
}

@freezed
class InterviewResponse with _$InterviewResponse {
  const factory InterviewResponse({
    @Default([]) List<InterviewQuestion> questions,
  }) = _InterviewResponse;

  factory InterviewResponse.fromJson(Map<String, dynamic> json) => _$InterviewResponseFromJson(json);
}
