import 'package:freezed_annotation/freezed_annotation.dart';

part 'resume_model.freezed.dart';
part 'resume_model.g.dart';

@freezed
class PersonalInfo with _$PersonalInfo {
  const factory PersonalInfo({
    @Default('') String name,
    String? photoPath,
    @Default('') String email,
    @Default('') String phone,
    @Default('') String address,
    @Default('') String linkedin,
    @Default('') String github,
    @Default('') String portfolio,
  }) = _PersonalInfo;

  factory PersonalInfo.fromJson(Map<String, dynamic> json) => _$PersonalInfoFromJson(json);
}

@freezed
class Experience with _$Experience {
  const factory Experience({
    required String id,
    @Default('') String company,
    @Default('') String role,
    @Default('') String startDate,
    @Default('') String endDate,
    @Default(false) bool isCurrent,
    @Default('') String description,
  }) = _Experience;

  factory Experience.fromJson(Map<String, dynamic> json) => _$ExperienceFromJson(json);
}

@freezed
class Education with _$Education {
  const factory Education({
    required String id,
    @Default('') String institution,
    @Default('') String degree,
    @Default('') String fieldOfStudy,
    @Default('') String startDate,
    @Default('') String endDate,
    String? grade,
  }) = _Education;

  factory Education.fromJson(Map<String, dynamic> json) => _$EducationFromJson(json);
}

@freezed
class Project with _$Project {
  const factory Project({
    required String id,
    @Default('') String name,
    @Default('') String role,
    @Default('') String description,
    String? link,
    @Default([]) List<String> technologies,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) => _$ProjectFromJson(json);
}

@freezed
class Skill with _$Skill {
  const factory Skill({
    @Default('') String name,
    @Default('Intermediate') String level, // Beginner, Intermediate, Expert
    @Default('Technical') String category, // Technical, Soft
  }) = _Skill;

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);
}

@freezed
class Language with _$Language {
  const factory Language({
    @Default('') String name,
    @Default('Fluent') String proficiency, // Native, Fluent, Conversational, Basic
  }) = _Language;

  factory Language.fromJson(Map<String, dynamic> json) => _$LanguageFromJson(json);
}

@freezed
class Certificate with _$Certificate {
  const factory Certificate({
    required String id,
    @Default('') String name,
    @Default('') String issuer,
    @Default('') String issueDate,
    String? expirationDate,
    String? credentialUrl,
  }) = _Certificate;

  factory Certificate.fromJson(Map<String, dynamic> json) => _$CertificateFromJson(json);
}

@freezed
class Achievement with _$Achievement {
  const factory Achievement({
    required String id,
    @Default('') String title,
    @Default('') String date,
    @Default('') String description,
  }) = _Achievement;

  factory Achievement.fromJson(Map<String, dynamic> json) => _$AchievementFromJson(json);
}

@freezed
class Reference with _$Reference {
  const factory Reference({
    required String id,
    @Default('') String name,
    @Default('') String relationship,
    @Default('') String company,
    @Default('') String email,
    @Default('') String phone,
  }) = _Reference;

  factory Reference.fromJson(Map<String, dynamic> json) => _$ReferenceFromJson(json);
}

@freezed
class Resume with _$Resume {
  const factory Resume({
    required String id,
    @Default('Untitled Resume') String title,
    required DateTime updatedAt,
    @Default(PersonalInfo()) PersonalInfo personalInfo,
    @Default('') String summary,
    @Default([]) List<Skill> skills,
    @Default([]) List<Education> education,
    @Default([]) List<Experience> experience,
    @Default([]) List<Project> projects,
    @Default([]) List<Certificate> certificates,
    @Default([]) List<Language> languages,
    @Default([]) List<Achievement> achievements,
    @Default([]) List<Reference> references,
    @Default('Modern') String templateId,
    int? atsScore,
    String? atsFeedback,
  }) = _Resume;

  factory Resume.fromJson(Map<String, dynamic> json) => _$ResumeFromJson(json);
}
