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

class ProjectStep extends ConsumerStatefulWidget {
  const ProjectStep({super.key});

  @override
  ConsumerState<ProjectStep> createState() => _ProjectStepState();
}

class _ProjectStepState extends ConsumerState<ProjectStep> {
  bool _isEditing = false;
  Project? _editingProject;
  bool _isGeneratingDesc = false;

  // Controllers for editing
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _linkController = TextEditingController();
  final _techController = TextEditingController(); // comma-separated
  final _descriptionController = TextEditingController();

  void _startEditing([Project? proj]) {
    if (proj != null) {
      _editingProject = proj;
      _nameController.text = proj.name;
      _roleController.text = proj.role;
      _linkController.text = proj.link ?? '';
      _techController.text = proj.technologies.join(', ');
      _descriptionController.text = proj.description;
    } else {
      _editingProject = null;
      _nameController.clear();
      _roleController.clear();
      _linkController.clear();
      _techController.clear();
      _descriptionController.clear();
    }
    setState(() => _isEditing = true);
  }

  void _saveProject(Resume activeResume) {
    final updatedList = List<Project>.from(activeResume.projects);
    final techs = _techController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final proj = Project(
      id: _editingProject?.id ?? const Uuid().v4(),
      name: _nameController.text,
      role: _roleController.text,
      link: _linkController.text.isNotEmpty ? _linkController.text : null,
      technologies: techs,
      description: _descriptionController.text,
    );

    if (_editingProject != null) {
      final idx = updatedList.indexWhere((p) => p.id == _editingProject!.id);
      if (idx != -1) updatedList[idx] = proj;
    } else {
      updatedList.add(proj);
    }

    ref.read(activeResumeProvider.notifier).updateProjects(updatedList);
    setState(() => _isEditing = false);
  }

  void _deleteProject(Resume activeResume, String id) {
    final updatedList = List<Project>.from(activeResume.projects)
      ..removeWhere((p) => p.id == id);
    ref.read(activeResumeProvider.notifier).updateProjects(updatedList);
  }

  Future<void> _generateAIProjectDesc() async {
    final name = _nameController.text;
    final role = _roleController.text;
    final techs = _techController.text;
    final roughDraft = _descriptionController.text;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a project name before using AI.')),
      );
      return;
    }

    setState(() => _isGeneratingDesc = true);

    try {
      final aiService = ref.read(aiServiceProvider);
      final prompt = """
      Write a professional resume description for a software project with these details:
      Project Name: "$name"
      Role: "$role"
      Technologies Used: "$techs"
      Rough Details: "$roughDraft"

      Format the description as 2 to 3 professional, results-focused bullet points starting with strong action verbs (e.g. "- Developed and deployed a scalable X that decreased Y by Z%.").
      
      Return a JSON object conforming exactly to this structure:
      {
        "description": "- Bullet point 1\\n- Bullet point 2"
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
        final String desc = data['description'] ?? '';
        
        if (desc.isNotEmpty) {
          setState(() {
            _descriptionController.text = desc;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI project description generated successfully!')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating description: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingDesc = false);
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
              _editingProject == null ? 'Add Project' : 'Edit Project',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Project Name',
              hint: 'AI Chatbot Platform',
              controller: _nameController,
              prefixIcon: Icons.folder_open_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Your Role / Contribution',
              hint: 'Lead Full Stack Engineer',
              controller: _roleController,
              prefixIcon: Icons.badge_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Technologies Used (comma separated)',
              hint: 'Flutter, Dart, Firebase, Node.js',
              controller: _techController,
              prefixIcon: Icons.handyman_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Project Link (Optional)',
              hint: 'https://github.com/myusername/project',
              controller: _linkController,
              prefixIcon: Icons.link_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Project Description',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                OutlinedButton.icon(
                  onPressed: _isGeneratingDesc ? null : _generateAIProjectDesc,
                  icon: _isGeneratingDesc
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: const Text('Write with AI'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: '- Designed a cross-platform mobile app...\n- Implemented real-time communication...',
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
                    onPressed: () => _saveProject(activeResume),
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
                'Projects',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _startEditing(),
                icon: const Icon(Icons.add),
                label: const Text('Add Project'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'List key side projects, open-source work, or corporate project highlights.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (activeResume.projects.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    Icon(Icons.terminal_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No projects added yet',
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
              itemCount: activeResume.projects.length,
              itemBuilder: (context, index) {
                final proj = activeResume.projects[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(proj.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${proj.role} • ${proj.technologies.join(', ')}'),
                        if (proj.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            proj.description,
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
                          onPressed: () => _startEditing(proj),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProject(activeResume, proj.id),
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
