import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/boss/screens/boss_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/family/screens/family_screen.dart';
import '../../features/quests/screens/quest_approval_panel.dart';
import '../../features/quests/screens/quest_completion_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/skills/screens/skills_screen.dart';

/// Provider for GoRouter instance
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Add authentication redirect logic here
      return null;
    },
    routes: [
      // Home / Dashboard
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const DashboardScreen(),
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

          // Skills Routes
          GoRoute(
            path: 'skills',
            name: 'skills',
            builder: (context, state) => const SkillsScreen(),
          ),

          // Boss Routes
          GoRoute(
            path: 'boss',
            name: 'boss',
            builder: (context, state) => const BossScreen(),
          ),

          // Family Routes
          GoRoute(
            path: 'family',
            name: 'family',
            builder: (context, state) => const FamilyScreen(),
          ),

          // Settings Routes
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),

          // Profile Route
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
    ],

    // Error handler
    errorBuilder: (context, state) {
      return Scaffold(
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
      );
    },
  );
});
