import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ai_provider.dart';
import '../../../resume/presentation/providers/resume_provider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';

class InterviewScreen extends ConsumerStatefulWidget {
  final String resumeId;
  const InterviewScreen({super.key, required this.resumeId});

  @override
  ConsumerState<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends ConsumerState<InterviewScreen> {
  final _roleController = TextEditingController();
  String _experience = 'Mid-level';
  String _difficulty = 'Medium';

  @override
  void initState() {
    super.initState();
    // Load resume into active state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resumeListProvider).whenData((list) {
        final match = list.firstWhere((r) => r.id == widget.resumeId);
        ref.read(activeResumeProvider.notifier).setActive(match);
        
        // Autopopulate role from experience if available
        if (match.experience.isNotEmpty && _roleController.text.isEmpty) {
          _roleController.text = match.experience.first.role;
        }
      });
    });
  }

  @override
  void dispose() {
    _roleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    final interviewState = ref.watch(interviewQuestionsProvider);
    final theme = Theme.of(context);

    if (activeResume == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/preview/${widget.resumeId}'),
        ),
        title: const Text('Interview Simulator Prep'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Builder(
          builder: (context) {
            if (interviewState.isLoading) {
              return const CustomLoadingWidget(message: 'Gemini is evaluating your resume profile to formulate tailored interview questions...');
            }

            if (interviewState.error != null) {
              return CustomErrorWidget(
                error: interviewState.error!,
                onRetry: () {
                  ref.read(interviewQuestionsProvider.notifier).generateQuestions(
                        resume: activeResume,
                        role: _roleController.text,
                        experience: _experience,
                        difficulty: _difficulty,
                      );
                },
              );
            }

            final response = interviewState.data;

            if (response == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Interview Parameters', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          'Generate custom behavioral and technical interview questions based on your resume achievements and target role.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Target Job Role',
                          hint: 'Senior Mobile Architect',
                          controller: _roleController,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _experience,
                          decoration: const InputDecoration(labelText: 'Experience Level'),
                          items: ['Junior', 'Mid-level', 'Senior', 'Lead / Management']
                              .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _experience = val);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _difficulty,
                          decoration: const InputDecoration(labelText: 'Question Difficulty'),
                          items: ['Easy', 'Medium', 'Hard']
                              .map((diff) => DropdownMenuItem(value: diff, child: Text(diff)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _difficulty = val);
                          },
                        ),
                        const SizedBox(height: 32),
                        CustomButton(
                          label: 'Generate Questions',
                          icon: Icons.question_answer_outlined,
                          onPressed: () {
                            if (_roleController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a target job role.')),
                              );
                              return;
                            }
                            ref.read(interviewQuestionsProvider.notifier).generateQuestions(
                                  resume: activeResume,
                                  role: _roleController.text,
                                  experience: _experience,
                                  difficulty: _difficulty,
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: response.questions.length,
                      itemBuilder: (context, index) {
                        final q = response.questions[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          child: ExpansionTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                              child: Text('${index + 1}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                            ),
                            title: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                q.question,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            children: [
                              const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Suggested Answer Guide:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue)),
                                    const SizedBox(height: 8),
                                    Text(
                                      q.answer,
                                      style: TextStyle(fontSize: 13, height: 1.4, color: theme.colorScheme.onSurface.withOpacity(0.85)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ref.read(interviewQuestionsProvider.notifier).clear();
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Back to Setup'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
