import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/resume_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../ai/presentation/providers/ai_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Dialog to Import Resume by picking TXT file or pasting text
  Future<void> _showImportDialog(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final textController = TextEditingController();
    bool isAnalyzing = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (isAnalyzing) {
              return AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),
                    CircularProgressIndicator(color: theme.colorScheme.primary),
                    const SizedBox(height: 24),
                    const Text('Gemini is parsing and structuring your resume...', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('This transforms raw text into a standard model structure.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              );
            }

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.cloud_upload_outlined, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Import Existing Resume'),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select a text file (.txt) containing your resume details, or paste the text directly below.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final result = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['txt'],
                          );
                          if (result != null && result.files.single.path != null) {
                            final file = File(result.files.single.path!);
                            final contents = await file.readAsString();
                            textController.text = contents;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('TXT file loaded successfully!')),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error reading file: $e')),
                          );
                        }
                      },
                      icon: const Icon(Icons.file_open_outlined),
                      label: const Text('Upload TXT File'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: textController,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        hintText: 'Or paste your resume text here...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final text = textController.text.trim();
                    if (text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please upload a file or paste text.')),
                      );
                      return;
                    }

                    setDialogState(() => isAnalyzing = true);

                    try {
                      final aiService = ref.read(aiServiceProvider);
                      final importedResume = await aiService.importResumeFromText(text);
                      
                      // Save imported resume
                      await ref.read(resumeListProvider.notifier).updateResume(importedResume);
                      
                      if (context.mounted) {
                        Navigator.pop(context); // Close dialog
                        context.go('/preview/${importedResume.id}');
                      }
                    } catch (e) {
                      setDialogState(() => isAnalyzing = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error parsing resume: ${e.toString()}')),
                      );
                    }
                  },
                  child: const Text('Analyze & Structure'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumesAsync = ref.watch(resumeListProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome, color: Colors.deepPurpleAccent),
            SizedBox(width: 8),
            Text('AI Resume Architect'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              settings.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              final newMode = settings.themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              ref.read(settingsProvider.notifier).setThemeMode(newMode);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Header Welcome Block
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Build Your Perfect Resume',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create ATS-friendly, professional resumes with Google Gemini-powered optimizations and templates.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.go('/wizard'),
                          icon: const Icon(Icons.add, color: Colors.black),
                          label: const Text('Create New', style: TextStyle(color: Colors.black)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () => _showImportDialog(context, ref),
                          icon: const Icon(Icons.cloud_upload_outlined, color: Colors.white),
                          label: const Text('Import Resume', style: TextStyle(color: Colors.white)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white54),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Features Grid Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'AI Tools & Actions',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _buildActionCard(
                  context,
                  title: 'Create Resume',
                  subtitle: 'Multi-step design form',
                  icon: Icons.edit_document,
                  color: Colors.blue,
                  onTap: () => context.go('/wizard'),
                ),
                _buildActionCard(
                  context,
                  title: 'Import Resume',
                  subtitle: 'Structure via Gemini',
                  icon: Icons.drive_folder_upload,
                  color: Colors.teal,
                  onTap: () => _showImportDialog(context, ref),
                ),
                _buildActionCard(
                  context,
                  title: 'Cover Letter',
                  subtitle: 'Write matching pitches',
                  icon: Icons.mail_lock_outlined,
                  color: Colors.indigo,
                  onTap: () {
                    resumesAsync.whenData((list) {
                      if (list.isNotEmpty) {
                        context.go('/cover-letter/${list.first.id}');
                      } else {
                        _showNoResumesAlert(context);
                      }
                    });
                  },
                ),
                _buildActionCard(
                  context,
                  title: 'ATS Evaluator',
                  subtitle: 'Score compatibility',
                  icon: Icons.assessment_outlined,
                  color: Colors.orange,
                  onTap: () {
                    resumesAsync.whenData((list) {
                      if (list.isNotEmpty) {
                        context.go('/ats/${list.first.id}');
                      } else {
                        _showNoResumesAlert(context);
                      }
                    });
                  },
                ),
                _buildActionCard(
                  context,
                  title: 'Interview Simulator',
                  subtitle: 'Predict Qs and answers',
                  icon: Icons.quiz_outlined,
                  color: Colors.purple,
                  onTap: () {
                    resumesAsync.whenData((list) {
                      if (list.isNotEmpty) {
                        context.go('/interview/${list.first.id}');
                      } else {
                        _showNoResumesAlert(context);
                      }
                    });
                  },
                ),
                _buildActionCard(
                  context,
                  title: 'App Settings',
                  subtitle: 'Gemini Key & Themes',
                  icon: Icons.tune,
                  color: Colors.blueGrey,
                  onTap: () => context.go('/settings'),
                ),
              ],
            ),
          ),

          // Saved Resumes Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'My Saved Resumes',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Resumes List
          resumesAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48.0),
                      child: Column(
                        children: [
                          Icon(Icons.description_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No resumes created yet.',
                            style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final resume = list[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      child: Card(
                        elevation: 1,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.article_outlined, color: theme.colorScheme.primary),
                          ),
                          title: Text(
                            resume.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Last updated: ${resume.updatedAt.day}/${resume.updatedAt.month}/${resume.updatedAt.year} • Template: ${resume.templateId}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_red_eye_outlined, color: Colors.blue),
                                onPressed: () => context.go('/preview/${resume.id}'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete Resume'),
                                      content: const Text('Are you sure you want to delete this resume?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    ref.read(resumeListProvider.notifier).deleteResume(resume.id);
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () => context.go('/preview/${resume.id}'),
                        ),
                      ),
                    );
                  },
                  childCount: list.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator())),
            ),
            error: (e, st) => SliverToBoxAdapter(
              child: Center(child: Padding(padding: const EdgeInsets.all(32.0), child: Text('Error: $e'))),
            ),
          ),
          
          // Extra bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.08)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: theme.colorScheme.onBackground.withOpacity(0.5), fontSize: 10),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showNoResumesAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Resume Found'),
        content: const Text('Please create or import a resume first to use this AI utility.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
