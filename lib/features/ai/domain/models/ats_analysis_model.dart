import 'package:freezed_annotation/freezed_annotation.dart';

part 'ats_analysis_model.freezed.dart';
part 'ats_analysis_model.g.dart';

@freezed
class AtsAnalysis with _$AtsAnalysis {
  const factory AtsAnalysis({
    @Default(0) int score,
    @Default([]) List<String> missingKeywords,
    @Default([]) List<String> suggestions,
    @Default([]) List<String> weakAreas,
    @Default([]) List<String> strongAreas,
  }) = _AtsAnalysis;

  factory AtsAnalysis.fromJson(Map<String, dynamic> json) => _$AtsAnalysisFromJson(json);
}
