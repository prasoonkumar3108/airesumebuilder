import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/resume_provider.dart';
import '../widgets/personal_info_step.dart';
import '../widgets/summary_step.dart';
import '../widgets/skills_step.dart';
import '../widgets/experience_step.dart';
import '../widgets/education_step.dart';
import '../widgets/project_step.dart';
import '../widgets/additional_info_step.dart';

class ResumeWizardScreen extends ConsumerStatefulWidget {
  final String? resumeId;
  const ResumeWizardScreen({super.key, this.resumeId});

  @override
  ConsumerState<ResumeWizardScreen> createState() => _ResumeWizardScreenState();
}

class _ResumeWizardScreenState extends ConsumerState<ResumeWizardScreen> {
  int _currentStep = 0;
  bool _isLoading = true;

  final List<String> _stepTitles = [
    'Personal Info',
    'Summary',
    'Skills & Languages',
    'Experience',
    'Education',
    'Projects',
    'Certificates & More',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.resumeId != null) {
        // Load existing resume
        final resumesAsync = ref.read(resumeListProvider);
        resumesAsync.when(
          data: (list) {
            final match = list.firstWhere(
              (r) => r.id == widget.resumeId,
              orElse: () => throw Exception("Resume not found"),
            );
            ref.read(activeResumeProvider.notifier).setActive(match);
            setState(() => _isLoading = false);
          },
          loading: () {},
          error: (e, st) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error loading resume: $e')),
            );
            context.go('/');
          },
        );
      } else {
        // Create new draft resume
        final newResume = await ref.read(resumeListProvider.notifier).createNewResume();
        ref.read(activeResumeProvider.notifier).setActive(newResume);
        setState(() => _isLoading = false);
      }
    });
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return const PersonalInfoStep();
      case 1:
        return const SummaryStep();
      case 2:
        return const SkillsStep();
      case 3:
        return const ExperienceStep();
      case 4:
        return const EducationStep();
      case 5:
        return const ProjectStep();
      case 6:
        return const AdditionalInfoStep();
      default:
        return const SizedBox();
    }
  }

  void _nextStep(String resumeId) {
    if (_currentStep < _stepTitles.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Completed, navigate to Preview
      context.go('/preview/$resumeId');
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    final theme = Theme.of(context);

    if (_isLoading || activeResume == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Return to dashboard
            context.go('/');
          },
        ),
        title: TextField(
          controller: TextEditingController(text: activeResume.title)
            ..selection = TextSelection.collapsed(offset: activeResume.title.length),
          style: theme.appBarTheme.titleTextStyle,
          decoration: const InputDecoration(
            hintText: 'Resume Title',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (val) {
            ref.read(activeResumeProvider.notifier).updateTitle(val);
          },
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/preview/${activeResume.id}'),
            icon: const Icon(Icons.remove_red_eye_outlined),
            label: const Text('Preview'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Step progress indicator bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: theme.colorScheme.surface,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step ${_currentStep + 1} of ${_stepTitles.length}',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _stepTitles[_currentStep],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_currentStep + 1) / _stepTitles.length,
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 6,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Main Step Content
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: _buildStepContent(_currentStep),
            ),
          ),

          // Bottom Navigation Buttons
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentStep > 0)
                  OutlinedButton.icon(
                    onPressed: _prevStep,
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                else
                  const SizedBox(),
                
                ElevatedButton.icon(
                  onPressed: () => _nextStep(activeResume.id),
                  icon: Icon(_currentStep == _stepTitles.length - 1 ? Icons.done : Icons.chevron_right),
                  label: Text(_currentStep == _stepTitles.length - 1 ? 'Finish & Preview' : 'Save & Continue'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
