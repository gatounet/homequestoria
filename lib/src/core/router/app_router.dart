import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/quests/screens/quest_approval_panel.dart';
import '../../features/quests/screens/quest_completion_screen.dart';

/// Provider for GoRouter instance
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Add authentication redirect logic here
      // return null to proceed with normal navigation
      return null;
    },
    routes: [
      // Home / Dashboard
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: Text('Dashboard Screen - To be implemented'),
          ),
        ),
        routes: [
          // Quest Routes
          GoRoute(
            path: 'quests/:questId/complete',
            name: 'questComplete',
            builder: (context, state) {
              final questId = state.pathParameters['questId']!;
              final uri = state.uri;
              final memberId = uri.queryParameters['memberId'] ?? 'unknown';
              final title = uri.queryParameters['title'] ?? 'Quest';

              return QuestCompletionScreen(
                questId: questId,
                questTitle: title,
                memberId: memberId,
              );
            },
          ),
          GoRoute(
            path: 'quests/:questId/approve',
            name: 'questApprove',
            builder: (context, state) {
              final questId = state.pathParameters['questId']!;
              final uri = state.uri;
              final title = uri.queryParameters['title'] ?? 'Quest';

              return QuestApprovalPanel(
                questId: questId,
                questTitle: title,
              );
            },
          ),
          // Profile Routes
          GoRoute(
            path: 'profile/:memberId',
            name: 'profile',
            builder: (context, state) {
              final memberId = state.pathParameters['memberId']!;
              return Scaffold(
                appBar: AppBar(title: Text('Profile: $memberId')),
                body: const Center(
                  child: Text('Profile Screen - To be implemented'),
                ),
              );
            },
          ),
          // Skills Routes
          GoRoute(
            path: 'skills',
            name: 'skills',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Skills Screen - To be implemented')),
            ),
          ),
          // Boss Routes
          GoRoute(
            path: 'boss',
            name: 'boss',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Boss Screen - To be implemented')),
            ),
          ),
          // Family Routes
          GoRoute(
            path: 'family',
            name: 'family',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Family Screen - To be implemented')),
            ),
          ),
          GoRoute(
            path: 'family/members',
            name: 'familyMembers',
            builder: (context, state) => const Scaffold(
              body: Center(
                child: Text('Family Members Screen - To be implemented'),
              ),
            ),
          ),
          // Settings Routes
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Settings Screen - To be implemented')),
            ),
          ),
        ],
      ),
      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Login Screen - To be implemented')),
        ),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Signup Screen - To be implemented')),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: Text('Forgot Password Screen - To be implemented'),
          ),
        ),
      ),
      // Onboarding Routes
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Onboarding Screen - To be implemented')),
        ),
      ),
      // Splash Screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Splash Screen - To be implemented')),
        ),
      ),
    ],
    // Error handler
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('❌ Page not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
