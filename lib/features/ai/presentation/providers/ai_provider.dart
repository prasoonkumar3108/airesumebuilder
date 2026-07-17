import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../resume/domain/models/resume_model.dart';
import '../../data/services/ai_service.dart';
import '../../domain/models/ats_analysis_model.dart';
import '../../domain/models/cover_letter_model.dart';
import '../../domain/models/interview_model.dart';

final aiServiceProvider = Provider<AIService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final settings = ref.watch(settingsProvider);
  return AIService(dioClient, settings.apiKey);
});

// State classes for Async actions
class AIScreenState<T> {
  final bool isLoading;
  final String? error;
  final T? data;

  const AIScreenState({
    this.isLoading = false,
    this.error,
    this.data,
  });

  AIScreenState<T> copyWith({
    bool? isLoading,
    String? error,
    T? data,
  }) {
    return AIScreenState<T>(
      isLoading: isLoading ?? this.isLoading,
      error: error, // Can clear error by sending null, but let's allow it to reset
      data: data ?? this.data,
    );
  }
}

// 1. ATS Checker State & Notifier
class AtsNotifier extends StateNotifier<AIScreenState<AtsAnalysis>> {
  final AIService _aiService;

  AtsNotifier(this._aiService) : super(const AIScreenState());

  Future<void> runAnalysis(Resume resume) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final analysis = await _aiService.analyzeAts(resume);
      state = AIScreenState(data: analysis);
    } catch (e) {
      state = AIScreenState(error: e.toString());
    }
  }

  void clear() {
    state = const AIScreenState();
  }
}

final atsAnalysisProvider =
    StateNotifierProvider.autoDispose<AtsNotifier, AIScreenState<AtsAnalysis>>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return AtsNotifier(aiService);
});

// 2. Cover Letter Generator State & Notifier
class CoverLetterNotifier extends StateNotifier<AIScreenState<CoverLetter>> {
  final AIService _aiService;

  CoverLetterNotifier(this._aiService) : super(const AIScreenState());

  Future<void> generateCoverLetter({
    required Resume resume,
    required String companyName,
    required String jobTitle,
    String recipientName = 'Hiring Manager',
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final coverLetter = await _aiService.generateCoverLetter(
        resume: resume,
        companyName: companyName,
        jobTitle: jobTitle,
        recipientName: recipientName,
      );
      state = AIScreenState(data: coverLetter);
    } catch (e) {
      state = AIScreenState(error: e.toString());
    }
  }

  void updateContent(String text) {
    if (state.data == null) return;
    state = AIScreenState(
      data: state.data!.copyWith(content: text),
    );
  }

  void clear() {
    state = const AIScreenState();
  }
}

final coverLetterProvider =
    StateNotifierProvider.autoDispose<CoverLetterNotifier, AIScreenState<CoverLetter>>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return CoverLetterNotifier(aiService);
});

// 3. Interview Simulator State & Notifier
class InterviewQuestionsNotifier extends StateNotifier<AIScreenState<InterviewResponse>> {
  final AIService _aiService;

  InterviewQuestionsNotifier(this._aiService) : super(const AIScreenState());

  Future<void> generateQuestions({
    required Resume resume,
    required String role,
    required String experience,
    required String difficulty,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _aiService.generateInterviewQuestions(
        resume: resume,
        role: role,
        experience: experience,
        difficulty: difficulty,
      );
      state = AIScreenState(data: response);
    } catch (e) {
      state = AIScreenState(error: e.toString());
    }
  }

  void clear() {
    state = const AIScreenState();
  }
}

final interviewQuestionsProvider = StateNotifierProvider.autoDispose<
    InterviewQuestionsNotifier, AIScreenState<InterviewResponse>>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return InterviewQuestionsNotifier(aiService);
});

// 4. Resume Improver Notifier
class ResumeImproveNotifier extends StateNotifier<AIScreenState<Resume>> {
  final AIService _aiService;

  ResumeImproveNotifier(this._aiService) : super(const AIScreenState());

  Future<Resume?> runImprovement(Resume resume) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final improved = await _aiService.optimizeResume(resume);
      state = AIScreenState(data: improved);
      return improved;
    } catch (e) {
      state = AIScreenState(error: e.toString());
      return null;
    }
  }

  void clear() {
    state = const AIScreenState();
  }
}

final resumeImproveProvider =
    StateNotifierProvider.autoDispose<ResumeImproveNotifier, AIScreenState<Resume>>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ResumeImproveNotifier(aiService);
});
