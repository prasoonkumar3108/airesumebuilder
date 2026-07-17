import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/resume/presentation/screens/home_screen.dart';
import '../../features/resume/presentation/screens/resume_wizard_screen.dart';
import '../../features/pdf/presentation/screens/preview_screen.dart';
import '../../features/ai/presentation/screens/ats_screen.dart';
import '../../features/ai/presentation/screens/interview_screen.dart';
import '../../features/ai/presentation/screens/cover_letter_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/wizard',
      builder: (context, state) {
        final resumeId = state.uri.queryParameters['id'];
        return ResumeWizardScreen(resumeId: resumeId);
      },
    ),
    GoRoute(
      path: '/preview/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PreviewScreen(resumeId: id);
      },
    ),
    GoRoute(
      path: '/ats/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AtsScreen(resumeId: id);
      },
    ),
    GoRoute(
      path: '/interview/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return InterviewScreen(resumeId: id);
      },
    ),
    GoRoute(
      path: '/cover-letter/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return CoverLetterScreen(resumeId: id);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
