import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/custom_button.dart';

class EducationStep extends ConsumerStatefulWidget {
  const EducationStep({super.key});

  @override
  ConsumerState<EducationStep> createState() => _EducationStepState();
}

class _EducationStepState extends ConsumerState<EducationStep> {
  bool _isEditing = false;
  Education? _editingEducation;

  // Controllers for editing
  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldOfStudyController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _gradeController = TextEditingController();

  void _startEditing([Education? edu]) {
    if (edu != null) {
      _editingEducation = edu;
      _institutionController.text = edu.institution;
      _degreeController.text = edu.degree;
      _fieldOfStudyController.text = edu.fieldOfStudy;
      _startDateController.text = edu.startDate;
      _endDateController.text = edu.endDate;
      _gradeController.text = edu.grade ?? '';
    } else {
      _editingEducation = null;
      _institutionController.clear();
      _degreeController.clear();
      _fieldOfStudyController.clear();
      _startDateController.clear();
      _endDateController.clear();
      _gradeController.clear();
    }
    setState(() => _isEditing = true);
  }

  void _saveEducation(Resume activeResume) {
    final updatedList = List<Education>.from(activeResume.education);
    final edu = Education(
      id: _editingEducation?.id ?? const Uuid().v4(),
      institution: _institutionController.text,
      degree: _degreeController.text,
      fieldOfStudy: _fieldOfStudyController.text,
      startDate: _startDateController.text,
      endDate: _endDateController.text,
      grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
    );

    if (_editingEducation != null) {
      final idx = updatedList.indexWhere((e) => e.id == _editingEducation!.id);
      if (idx != -1) updatedList[idx] = edu;
    } else {
      updatedList.add(edu);
    }

    ref.read(activeResumeProvider.notifier).updateEducation(updatedList);
    setState(() => _isEditing = false);
  }

  void _deleteEducation(Resume activeResume, String id) {
    final updatedList = List<Education>.from(activeResume.education)
      ..removeWhere((e) => e.id == id);
    ref.read(activeResumeProvider.notifier).updateEducation(updatedList);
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
              _editingEducation == null ? 'Add Education' : 'Edit Education',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'School / University',
              hint: 'Stanford University',
              controller: _institutionController,
              prefixIcon: Icons.school_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Degree',
              hint: 'Bachelor of Science',
              controller: _degreeController,
              prefixIcon: Icons.workspace_premium_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Field of Study',
              hint: 'Computer Science',
              controller: _fieldOfStudyController,
              prefixIcon: Icons.menu_book_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Start Date',
                    hint: 'Sep 2017',
                    controller: _startDateController,
                    prefixIcon: Icons.calendar_month_outlined,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'End Date',
                    hint: 'Jun 2021',
                    controller: _endDateController,
                    prefixIcon: Icons.calendar_month_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'GPA / Grade (Optional)',
              hint: '3.8 / 4.0 or First Class',
              controller: _gradeController,
              prefixIcon: Icons.grade_outlined,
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
                    onPressed: () => _saveEducation(activeResume),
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
                'Education',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _startEditing(),
                icon: const Icon(Icons.add),
                label: const Text('Add Education'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'List your academic degrees and studies.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (activeResume.education.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    Icon(Icons.school_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No education added yet',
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
              itemCount: activeResume.education.length,
              itemBuilder: (context, index) {
                final edu = activeResume.education[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text('${edu.degree} in ${edu.fieldOfStudy}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${edu.institution} • ${edu.startDate} - ${edu.endDate}${edu.grade != null ? ' (GPA: ${edu.grade})' : ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _startEditing(edu),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteEducation(activeResume, edu.id),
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
