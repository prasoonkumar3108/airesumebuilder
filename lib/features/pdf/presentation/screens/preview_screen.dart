import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import '../../../resume/presentation/providers/resume_provider.dart';
import '../../../resume/domain/models/resume_model.dart';
import '../../../../core/utils/pdf_generator.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final String resumeId;
  const PreviewScreen({super.key, required this.resumeId});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  final List<String> _templates = [
    'Modern',
    'Professional',
    'Minimal',
    'Elegant',
    'Corporate',
    'Creative',
    'Blue',
    'Black',
    'Executive',
    'Developer',
  ];

  @override
  void initState() {
    super.initState();
    // Load resume into active state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resumeListProvider).whenData((list) {
        final match = list.firstWhere((r) => r.id == widget.resumeId);
        ref.read(activeResumeProvider.notifier).setActive(match);
      });
    });
  }

  void _duplicate(Resume resume) async {
    final copy = await ref.read(resumeListProvider.notifier).duplicateResume(resume.id);
    if (copy != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resume duplicated successfully!')),
      );
      context.go('/preview/${copy.id}');
    }
  }

  void _delete(Resume resume) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Resume'),
        content: const Text('Are you sure you want to permanently delete this resume?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(resumeListProvider.notifier).deleteResume(resume.id);
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    final theme = Theme.of(context);

    if (activeResume == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: Text(activeResume.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Details',
            onPressed: () => context.go('/wizard?id=${activeResume.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.copy_all_outlined),
            tooltip: 'Duplicate',
            onPressed: () => _duplicate(activeResume),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Delete',
            onPressed: () => _delete(activeResume),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Quick navigation to AI features
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: theme.colorScheme.primary.withOpacity(0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.analytics_outlined, size: 16),
                  label: const Text('ATS Score'),
                  onPressed: () => context.go('/ats/${activeResume.id}'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.mail_outline, size: 16),
                  label: const Text('Cover Letter'),
                  onPressed: () => context.go('/cover-letter/${activeResume.id}'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.forum_outlined, size: 16),
                  label: const Text('Interview Qs'),
                  onPressed: () => context.go('/interview/${activeResume.id}'),
                ),
              ],
            ),
          ),
          
          // PDF preview frame
          Expanded(
            child: PdfPreview(
              build: (format) => PdfGenerator.generate(activeResume, activeResume.templateId),
              useActions: true,
              canChangePageFormat: false,
              canChangeOrientation: false,
              loadingWidget: const Center(child: CircularProgressIndicator()),
              onError: (context, error) => Center(child: Text('Error rendering PDF: $error')),
            ),
          ),

          // Template Switcher (Horizontal Selector)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                )
              ]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
                  child: Text(
                    'Select Design Template',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                      final template = _templates[index];
                      final isSelected = activeResume.templateId == template;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          label: Text(template),
                          selected: isSelected,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              ref.read(activeResumeProvider.notifier).updateTemplate(template);
                            }
                          },
                        ),
                      );
                    },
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
