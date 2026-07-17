import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';

class SkillsStep extends ConsumerStatefulWidget {
  const SkillsStep({super.key});

  @override
  ConsumerState<SkillsStep> createState() => _SkillsStepState();
}

class _SkillsStepState extends ConsumerState<SkillsStep> {
  // Skill inputs
  final _skillNameController = TextEditingController();
  String _skillLevel = 'Intermediate';
  String _skillCategory = 'Technical';

  // Language inputs
  final _langNameController = TextEditingController();
  String _langProficiency = 'Fluent';

  void _addSkill(Resume activeResume) {
    final name = _skillNameController.text.trim();
    if (name.isEmpty) return;

    // Check for duplicates
    if (activeResume.skills.any((s) => s.name.toLowerCase() == name.toLowerCase())) {
      _skillNameController.clear();
      return;
    }

    final updated = List<Skill>.from(activeResume.skills)
      ..add(Skill(name: name, level: _skillLevel, category: _skillCategory));
    
    ref.read(activeResumeProvider.notifier).updateSkills(updated);
    _skillNameController.clear();
    setState(() {
      _skillLevel = 'Intermediate';
    });
  }

  void _removeSkill(Resume activeResume, String name) {
    final updated = List<Skill>.from(activeResume.skills)
      ..removeWhere((s) => s.name == name);
    ref.read(activeResumeProvider.notifier).updateSkills(updated);
  }

  void _addLanguage(Resume activeResume) {
    final name = _langNameController.text.trim();
    if (name.isEmpty) return;

    // Check for duplicates
    if (activeResume.languages.any((l) => l.name.toLowerCase() == name.toLowerCase())) {
      _langNameController.clear();
      return;
    }

    final updated = List<Language>.from(activeResume.languages)
      ..add(Language(name: name, proficiency: _langProficiency));
    
    ref.read(activeResumeProvider.notifier).updateLanguages(updated);
    _langNameController.clear();
  }

  void _removeLanguage(Resume activeResume, String name) {
    final updated = List<Language>.from(activeResume.languages)
      ..removeWhere((l) => l.name == name);
    ref.read(activeResumeProvider.notifier).updateLanguages(updated);
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    if (activeResume == null) return const SizedBox();

    final theme = Theme.of(context);

    // Group skills by category
    final technicalSkills = activeResume.skills.where((s) => s.category == 'Technical').toList();
    final softSkills = activeResume.skills.where((s) => s.category == 'Soft').toList();
    final toolsSkills = activeResume.skills.where((s) => s.category == 'Tools' || s.category == 'Other').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skills',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add technical skills, tools, and soft skills to make your resume ATS friendly.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          
          // Skill Input Area
          Card(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Skill Name',
                          hint: 'Flutter or Communication',
                          controller: _skillNameController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: ElevatedButton(
                          onPressed: () => _addSkill(activeResume),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                          child: const Icon(Icons.add),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _skillCategory,
                          decoration: const InputDecoration(labelText: 'Category', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                          items: ['Technical', 'Soft', 'Tools']
                              .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _skillCategory = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _skillLevel,
                          decoration: const InputDecoration(labelText: 'Level', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                          items: ['Beginner', 'Intermediate', 'Expert']
                              .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _skillLevel = val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Technical Skills chips
          if (technicalSkills.isNotEmpty) ...[
            Text('Technical Skills', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: technicalSkills.map((s) => Chip(
                label: Text('${s.name} (${s.level})'),
                onDeleted: () => _removeSkill(activeResume, s.name),
                deleteIconColor: Colors.red,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Soft Skills chips
          if (softSkills.isNotEmpty) ...[
            Text('Soft Skills', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: softSkills.map((s) => Chip(
                label: Text('${s.name} (${s.level})'),
                onDeleted: () => _removeSkill(activeResume, s.name),
                deleteIconColor: Colors.red,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Tools chips
          if (toolsSkills.isNotEmpty) ...[
            Text('Tools / Technologies', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: toolsSkills.map((s) => Chip(
                label: Text('${s.name} (${s.level})'),
                onDeleted: () => _removeSkill(activeResume, s.name),
                deleteIconColor: Colors.red,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          const Divider(height: 32),

          // Languages Section
          Text(
            'Languages',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add languages you speak and your proficiency.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),

          Card(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      label: 'Language Name',
                      hint: 'Spanish or French',
                      controller: _langNameController,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: _langProficiency,
                      decoration: const InputDecoration(labelText: 'Proficiency', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      items: ['Native', 'Fluent', 'Conversational', 'Basic']
                          .map((prof) => DropdownMenuItem(value: prof, child: Text(prof)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _langProficiency = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: ElevatedButton(
                      onPressed: () => _addLanguage(activeResume),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: activeResume.languages.map((l) => Chip(
              label: Text('${l.name} (${l.proficiency})'),
              onDeleted: () => _removeLanguage(activeResume, l.name),
              deleteIconColor: Colors.red,
            )).toList(),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
