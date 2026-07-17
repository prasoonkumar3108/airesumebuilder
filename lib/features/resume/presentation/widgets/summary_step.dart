import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../ai/presentation/providers/ai_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';

class SummaryStep extends ConsumerStatefulWidget {
  const SummaryStep({super.key});

  @override
  ConsumerState<SummaryStep> createState() => _SummaryStepState();
}

class _SummaryStepState extends ConsumerState<SummaryStep> {
  bool _isGenerating = false;

  Future<void> _generateAISummary(Resume resume) async {
    final promptController = TextEditingController();

    // Ask user for a quick description of themselves to guide the AI
    final userBrief = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.deepPurple),
            SizedBox(width: 8),
            Text('AI Summary Writer'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter a few keywords, your core role, or years of experience (e.g., "Mobile dev, 3 yrs experience, expert in Flutter and Firebase").',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: promptController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Describe yourself in a few words...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, promptController.text),
            child: const Text('Write Summary'),
          ),
        ],
      ),
    );

    if (userBrief == null || userBrief.trim().isEmpty) return;

    setState(() => _isGenerating = true);

    try {
      final aiService = ref.read(aiServiceProvider);
      
      // Let's create an optimized prompt for writing summary
      final prompt = """
      Write a compelling, professional resume summary (around 3 to 4 sentences, 50-80 words) based on the following user description.
      
      Candidate description: "$userBrief"
      
      Return a JSON object conforming exactly to this structure:
      {
        "summary": "Compelling summary paragraph written here using action words and a professional tone."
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
        final String generatedSummary = data['summary'] ?? '';
        
        if (generatedSummary.isNotEmpty) {
          ref.read(activeResumeProvider.notifier).updateSummary(generatedSummary);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI Summary generated successfully!')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating summary: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    if (activeResume == null) return const SizedBox();

    final theme = Theme.of(context);
    final summary = activeResume.summary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Professional Summary',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              OutlinedButton.icon(
                onPressed: _isGenerating ? null : () => _generateAISummary(activeResume),
                icon: _isGenerating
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
          const Text(
            'Introduce yourself, highlight your primary achievements, and mention your professional goals.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Summary Details',
            hint: 'A passionate developer with experience in building high-quality mobile applications...',
            isMultiline: true,
            controller: TextEditingController(text: summary)
              ..selection = TextSelection.collapsed(offset: summary.length),
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updateSummary(val);
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
