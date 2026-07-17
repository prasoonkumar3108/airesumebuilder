import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../providers/ai_provider.dart';
import '../../../resume/presentation/providers/resume_provider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';

class CoverLetterScreen extends ConsumerStatefulWidget {
  final String resumeId;
  const CoverLetterScreen({super.key, required this.resumeId});

  @override
  ConsumerState<CoverLetterScreen> createState() => _CoverLetterScreenState();
}

class _CoverLetterScreenState extends ConsumerState<CoverLetterScreen> {
  final _companyController = TextEditingController();
  final _titleController = TextEditingController();
  final _recipientController = TextEditingController(text: 'Hiring Manager');
  late TextEditingController _editorController;

  @override
  void initState() {
    super.initState();
    _editorController = TextEditingController();
    
    // Load resume into active state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resumeListProvider).whenData((list) {
        final match = list.firstWhere((r) => r.id == widget.resumeId);
        ref.read(activeResumeProvider.notifier).setActive(match);
      });
    });
  }

  @override
  void dispose() {
    _companyController.dispose();
    _titleController.dispose();
    _recipientController.dispose();
    _editorController.dispose();
    super.dispose();
  }

  Future<void> _exportToPdf(String name, String contact, String body) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(name, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text(contact, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                pw.Container(height: 1, color: PdfColors.grey400, margin: const pw.EdgeInsets.symmetric(vertical: 12)),
                pw.SizedBox(height: 16),
                pw.Text(body, style: const pw.TextStyle(fontSize: 11)),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Cover_Letter_${_companyController.text.replaceAll(' ', '_')}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    final coverLetterState = ref.watch(coverLetterProvider);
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
        title: const Text('AI Cover Letter Generator'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Builder(
          builder: (context) {
            if (coverLetterState.isLoading) {
              return const CustomLoadingWidget(message: 'Gemini is reading your resume and generating a matching cover letter...');
            }

            if (coverLetterState.error != null) {
              return CustomErrorWidget(
                error: coverLetterState.error!,
                onRetry: () {
                  ref.read(coverLetterProvider.notifier).generateCoverLetter(
                        resume: activeResume,
                        companyName: _companyController.text,
                        jobTitle: _titleController.text,
                        recipientName: _recipientController.text,
                      );
                },
              );
            }

            final letter = coverLetterState.data;

            if (letter == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Application Details', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          'AI uses details in your resume to customize paragraphs showing how your qualifications align with the target job details.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Target Job Title',
                          hint: 'Flutter Developer',
                          controller: _titleController,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Company Name',
                          hint: 'Google Inc.',
                          controller: _companyController,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Recipient (e.g. Hiring Manager)',
                          hint: 'Hiring Manager',
                          controller: _recipientController,
                        ),
                        const SizedBox(height: 32),
                        CustomButton(
                          label: 'Generate Cover Letter',
                          icon: Icons.auto_awesome,
                          onPressed: () {
                            if (_titleController.text.isEmpty || _companyController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill out the Job Title and Company Name.')),
                              );
                              return;
                            }
                            ref.read(coverLetterProvider.notifier).generateCoverLetter(
                                  resume: activeResume,
                                  companyName: _companyController.text,
                                  jobTitle: _titleController.text,
                                  recipientName: _recipientController.text,
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Sync generated cover letter to local editor controller if empty
            if (_editorController.text.isEmpty) {
              _editorController.text = letter.content;
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Generated Letter', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Expanded(
                          child: TextField(
                            controller: _editorController,
                            maxLines: null,
                            expands: true,
                            decoration: const InputDecoration(
                              alignLabelWithHint: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Share.share(_editorController.text, subject: 'My Cover Letter');
                          },
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Share'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final name = activeResume.personalInfo.name;
                            final contact = [
                              activeResume.personalInfo.email,
                              activeResume.personalInfo.phone,
                              activeResume.personalInfo.address
                            ].where((c) => c.isNotEmpty).join('  •  ');
                            _exportToPdf(name, contact, _editorController.text);
                          },
                          icon: const Icon(Icons.print_outlined),
                          label: const Text('Print / PDF'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _editorController.clear();
                      ref.read(coverLetterProvider.notifier).clear();
                    },
                    child: const Text('Create Another'),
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
