import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ai_provider.dart';
import '../../../resume/presentation/providers/resume_provider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';

class AtsScreen extends ConsumerWidget {
  final String resumeId;
  const AtsScreen({super.key, required this.resumeId});

  void _runAutoImprove(BuildContext context, WidgetRef ref, String key) async {
    final activeResume = ref.read(activeResumeProvider);
    if (activeResume == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.purple),
            SizedBox(width: 8),
            Text('AI Resume Auto-Improve'),
          ],
        ),
        content: const Text(
          'Gemini will improve the grammar, enhance bullet points using action verbs, and rewrite your summary to maximize your ATS score. This will overwrite your current text. Proceed?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Improve Resume', style: TextStyle(color: Colors.purple))),
        ],
      ),
    );

    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auto-improving resume... This might take a few seconds.')),
      );
      final notifier = ref.read(resumeImproveProvider.notifier);
      final improvedResume = await notifier.runImprovement(activeResume);
      if (improvedResume != null) {
        ref.read(activeResumeProvider.notifier).setActive(improvedResume);
        
        // Refresh ATS score as well
        ref.read(atsAnalysisProvider.notifier).runAnalysis(improvedResume);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume optimized and auto-saved!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeResume = ref.watch(activeResumeProvider);
    final theme = Theme.of(context);

    if (activeResume == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final atsState = ref.watch(atsAnalysisProvider);
    final improveState = ref.watch(resumeImproveProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/preview/$resumeId'),
        ),
        title: const Text('ATS Resume Optimization'),
      ),
      body: Builder(
        builder: (context) {
          if (atsState.isLoading || improveState.isLoading) {
            return CustomLoadingWidget(
              message: improveState.isLoading 
                  ? 'Gemini is optimizing your resume text for ATS...' 
                  : 'Analyzing resume details for ATS compatibility...',
            );
          }

          if (atsState.error != null) {
            return CustomErrorWidget(
              error: atsState.error!,
              onRetry: () => ref.read(atsAnalysisProvider.notifier).runAnalysis(activeResume),
            );
          }

          final analysis = atsState.data;

          if (analysis == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics_outlined, size: 80, color: theme.colorScheme.primary.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    const Text(
                      'Ready to evaluate your resume?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Analyze grammar, keyword matches, structure issues, and get direct actionable improvement tips.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      label: 'Analyze ATS Score',
                      onPressed: () => ref.read(atsAnalysisProvider.notifier).runAnalysis(activeResume),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Radial Progress Score
                Center(
                  child: Container(
                    width: 180,
                    height: 180,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: CircularProgressIndicator(
                            value: analysis.score / 100,
                            strokeWidth: 10,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              analysis.score >= 80 
                                  ? Colors.green 
                                  : analysis.score >= 50 
                                      ? Colors.amber 
                                      : Colors.red,
                            ),
                            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${analysis.score}%',
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: analysis.score >= 80 
                                    ? Colors.green 
                                    : analysis.score >= 50 
                                        ? Colors.amber 
                                        : Colors.red,
                              ),
                            ),
                            Text(
                              'ATS Score',
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),

                // AI Overwrite Action
                Card(
                  color: Colors.purple.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.purple, width: 0.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.purple, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Auto-Improve with Gemini', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                              Text(
                                'Instantly rewrite summary, experience details, and keywords for a better ATS rate.',
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, color: Colors.purple),
                          onPressed: () => _runAutoImprove(context, ref, resumeId),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                
                // 2. Missing Keywords
                _buildSectionCard(
                  context,
                  title: 'Missing Keywords',
                  icon: Icons.search_off,
                  iconColor: Colors.orange,
                  items: analysis.missingKeywords,
                  placeholder: 'All crucial keywords matched!',
                ),
                const SizedBox(height: 16),

                // 3. Suggestions
                _buildSectionCard(
                  context,
                  title: 'Improvement Suggestions',
                  icon: Icons.lightbulb_outline,
                  iconColor: Colors.amber,
                  items: analysis.suggestions,
                  placeholder: 'No suggestions, your resume looks perfect!',
                ),
                const SizedBox(height: 16),

                // 4. Strong Areas
                _buildSectionCard(
                  context,
                  title: 'Strong Areas',
                  icon: Icons.check_circle_outline,
                  iconColor: Colors.green,
                  items: analysis.strongAreas,
                  placeholder: 'No strong areas identified yet.',
                ),
                const SizedBox(height: 16),

                // 5. Weak Areas
                _buildSectionCard(
                  context,
                  title: 'Weak Areas',
                  icon: Icons.report_problem_outlined,
                  iconColor: Colors.red,
                  items: analysis.weakAreas,
                  placeholder: 'No weak areas identified.',
                ),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
    required String placeholder,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Divider(height: 24),
            if (items.isEmpty)
              Text(
                placeholder,
                style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
              )
            else
              ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item)),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}
