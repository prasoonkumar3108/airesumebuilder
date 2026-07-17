import 'package:freezed_annotation/freezed_annotation.dart';

part 'cover_letter_model.freezed.dart';
part 'cover_letter_model.g.dart';

@freezed
class CoverLetter with _$CoverLetter {
  const factory CoverLetter({
    required String id,
    required String resumeId,
    @Default('') String companyName,
    @Default('') String jobTitle,
    @Default('Hiring Manager') String recipientName,
    @Default('') String content,
    required DateTime createdAt,
  }) = _CoverLetter;

  factory CoverLetter.fromJson(Map<String, dynamic> json) => _$CoverLetterFromJson(json);
}
