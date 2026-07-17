import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/resume_model.dart';
import '../../data/repositories/resume_repository.dart';

final resumeRepositoryProvider = Provider<ResumeRepository>((ref) {
  return ResumeRepository();
});

class ResumeListNotifier extends StateNotifier<AsyncValue<List<Resume>>> {
  final ResumeRepository _repository;

  ResumeListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadResumes();
  }

  Future<void> loadResumes() async {
    try {
      state = const AsyncValue.loading();
      final list = await _repository.getResumes();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Resume> createNewResume({String? title}) async {
    final newResume = Resume(
      id: const Uuid().v4(),
      title: title ?? 'Untitled Resume',
      updatedAt: DateTime.now(),
      personalInfo: const PersonalInfo(),
    );
    await _repository.saveResume(newResume);
    await loadResumes();
    return newResume;
  }

  Future<void> updateResume(Resume resume) async {
    final updated = resume.copyWith(updatedAt: DateTime.now());
    await _repository.saveResume(updated);
    
    // Update local state if list is already loaded
    state.whenData((list) {
      final idx = list.indexWhere((r) => r.id == resume.id);
      if (idx != -1) {
        final newList = List<Resume>.from(list);
        newList[idx] = updated;
        newList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        state = AsyncValue.data(newList);
      } else {
        loadResumes();
      }
    });
  }

  Future<void> deleteResume(String id) async {
    await _repository.deleteResume(id);
    await loadResumes();
  }

  Future<Resume?> duplicateResume(String id) async {
    final copy = await _repository.duplicateResume(id);
    if (copy != null) {
      await loadResumes();
    }
    return copy;
  }
}

final resumeListProvider = StateNotifierProvider<ResumeListNotifier, AsyncValue<List<Resume>>>((ref) {
  final repo = ref.watch(resumeRepositoryProvider);
  return ResumeListNotifier(repo);
});

// Holds the resume currently being edited/viewed
class ActiveResumeNotifier extends StateNotifier<Resume?> {
  final Ref _ref;

  ActiveResumeNotifier(this._ref) : super(null);

  void setActive(Resume resume) {
    state = resume;
  }

  void updatePersonalInfo(PersonalInfo info) {
    if (state == null) return;
    state = state!.copyWith(personalInfo: info, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateSummary(String summary) {
    if (state == null) return;
    state = state!.copyWith(summary: summary, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateSkills(List<Skill> skills) {
    if (state == null) return;
    state = state!.copyWith(skills: skills, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateEducation(List<Education> education) {
    if (state == null) return;
    state = state!.copyWith(education: education, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateExperience(List<Experience> experience) {
    if (state == null) return;
    state = state!.copyWith(experience: experience, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateProjects(List<Project> projects) {
    if (state == null) return;
    state = state!.copyWith(projects: projects, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateCertificates(List<Certificate> certificates) {
    if (state == null) return;
    state = state!.copyWith(certificates: certificates, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateLanguages(List<Language> languages) {
    if (state == null) return;
    state = state!.copyWith(languages: languages, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateAchievements(List<Achievement> achievements) {
    if (state == null) return;
    state = state!.copyWith(achievements: achievements, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateReferences(List<Reference> references) {
    if (state == null) return;
    state = state!.copyWith(references: references, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateTemplate(String templateId) {
    if (state == null) return;
    state = state!.copyWith(templateId: templateId, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateAts(int score, String feedback) {
    if (state == null) return;
    state = state!.copyWith(atsScore: score, atsFeedback: feedback, updatedAt: DateTime.now());
    _saveDraft();
  }

  void updateTitle(String title) {
    if (state == null) return;
    state = state!.copyWith(title: title, updatedAt: DateTime.now());
    _saveDraft();
  }

  void _saveDraft() {
    if (state == null) return;
    _ref.read(resumeListProvider.notifier).updateResume(state!);
  }
}

final activeResumeProvider = StateNotifierProvider<ActiveResumeNotifier, Resume?>((ref) {
  return ActiveResumeNotifier(ref);
});
