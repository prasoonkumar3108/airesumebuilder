import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../ai/presentation/providers/ai_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/custom_button.dart';

class ExperienceStep extends ConsumerStatefulWidget {
  const ExperienceStep({super.key});

  @override
  ConsumerState<ExperienceStep> createState() => _ExperienceStepState();
}

class _ExperienceStepState extends ConsumerState<ExperienceStep> {
  bool _isEditing = false;
  Experience? _editingExperience;
  bool _isGeneratingBullets = false;

  // Controllers for editing
  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isCurrent = false;

  void _startEditing([Experience? exp]) {
    if (exp != null) {
      _editingExperience = exp;
      _companyController.text = exp.company;
      _roleController.text = exp.role;
      _startDateController.text = exp.startDate;
      _endDateController.text = exp.endDate;
      _descriptionController.text = exp.description;
      _isCurrent = exp.isCurrent;
    } else {
      _editingExperience = null;
      _companyController.clear();
      _roleController.clear();
      _startDateController.clear();
      _endDateController.clear();
      _descriptionController.clear();
      _isCurrent = false;
    }
    setState(() => _isEditing = true);
  }

  void _saveExperience(Resume activeResume) {
    final updatedList = List<Experience>.from(activeResume.experience);
    final exp = Experience(
      id: _editingExperience?.id ?? const Uuid().v4(),
      company: _companyController.text,
      role: _roleController.text,
      startDate: _startDateController.text,
      endDate: _isCurrent ? 'Present' : _endDateController.text,
      isCurrent: _isCurrent,
      description: _descriptionController.text,
    );

    if (_editingExperience != null) {
      final idx = updatedList.indexWhere((e) => e.id == _editingExperience!.id);
      if (idx != -1) updatedList[idx] = exp;
    } else {
      updatedList.add(exp);
    }

    ref.read(activeResumeProvider.notifier).updateExperience(updatedList);
    setState(() => _isEditing = false);
  }

  void _deleteExperience(Resume activeResume, String id) {
    final updatedList = List<Experience>.from(activeResume.experience)
      ..removeWhere((e) => e.id == id);
    ref.read(activeResumeProvider.notifier).updateExperience(updatedList);
  }

  Future<void> _generateAIBullets() async {
    final role = _roleController.text;
    final company = _companyController.text;
    final roughDraft = _descriptionController.text;

    if (role.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a role before using AI.')),
      );
      return;
    }

    setState(() => _isGeneratingBullets = true);

    try {
      final aiService = ref.read(aiServiceProvider);
      final prompt = """
      Convert the following job details and rough notes into 3 to 4 professional, ATS-friendly, result-oriented resume bullet points starting with strong action verbs.
      Role: "$role"
      Company: "$company"
      Rough description/notes: "$roughDraft"

      Return a JSON object conforming exactly to this structure:
      {
        "bulletPoints": "- Achieved X by doing Y resulting in Z.\\n- Improved process efficiency by A% using B.\\n- Led a team of C developers to launch D."
      }
      """;

      final rawResponse = await aiService.dio.post(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${ref.read(settingsProvider).apiKey}',
        data: {
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ],
          "generationConfig": {
            "responseMimeType": "application/json",
          }
        },
      );

      final candidates = rawResponse.data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final generatedText = candidates[0]['content']['parts'][0]['text'] as String;
        final Map<String, dynamic> data = jsonDecode(generatedText);
        final String bulletPoints = data['bulletPoints'] ?? '';
        
        if (bulletPoints.isNotEmpty) {
          setState(() {
            _descriptionController.text = bulletPoints;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI bullet points generated successfully!')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating bullet points: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingBullets = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    if (activeResume == null) return const SizedBox();

    final theme = Theme.of(context);

    if (_isEditing) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editingExperience == null ? 'Add Work Experience' : 'Edit Work Experience',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Job Title / Role',
              hint: 'Senior Software Engineer',
              controller: _roleController,
              prefixIcon: Icons.work_outline,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Company / Organization',
              hint: 'Google Inc.',
              controller: _companyController,
              prefixIcon: Icons.business_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Start Date',
                    hint: 'Jan 2021',
                    controller: _startDateController,
                    prefixIcon: Icons.calendar_month_outlined,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: _isCurrent ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                    firstChild: const Padding(
                      padding: EdgeInsets.only(top: 28.0),
                      child: Text(
                        'Present',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                      ),
                    ),
                    secondChild: CustomTextField(
                      label: 'End Date',
                      hint: 'Dec 2023',
                      controller: _endDateController,
                      prefixIcon: Icons.calendar_month_outlined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: _isCurrent,
                  onChanged: (val) {
                    setState(() {
                      _isCurrent = val ?? false;
                    });
                  },
                ),
                const Text('I currently work here'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job Description & Accomplishments',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                OutlinedButton.icon(
                  onPressed: _isGeneratingBullets ? null : _generateAIBullets,
                  icon: _isGeneratingBullets
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: const Text('Improve with AI'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: '- Developed custom feature X...\n- Led code refactoring efforts...',
              isMultiline: true,
              controller: _descriptionController,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    label: 'Save',
                    isFullWidth: false,
                    onPressed: () => _saveExperience(activeResume),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Work Experience',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _startEditing(),
                icon: const Icon(Icons.add),
                label: const Text('Add Work'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'List your previous jobs starting with your most recent one.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (activeResume.experience.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    Icon(Icons.work_history_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No work experience added yet',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeResume.experience.length,
              itemBuilder: (context, index) {
                final exp = activeResume.experience[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(exp.role, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${exp.company} • ${exp.startDate} - ${exp.endDate}'),
                        if (exp.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            exp.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: theme.colorScheme.onBackground.withOpacity(0.6)),
                          ),
                        ]
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _startEditing(exp),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteExperience(activeResume, exp.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
