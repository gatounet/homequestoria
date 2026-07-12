import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ============================================================================
// SCREEN IMPORTS - CHEMINS RELATIFS CORRECTS
// ============================================================================

// Auth Screens (Phase 4) - ✅ WITH ALIASES TO AVOID CONFLICTS
import '../../features/auth/screens/login_screen.dart' as login_screen;
import '../../features/auth/screens/signup_screen.dart' as signup_screen;

// Dashboard & Main Screens (Phase 2)
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/skills/screens/skills_screen.dart';
import '../../features/boss/screens/boss_screen.dart';
import '../../features/family/screens/family_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/quests/screens/quest_completion_screen.dart';
import '../../features/quests/screens/quest_approval_panel.dart';

// Advanced Screens (Phase 4)
import '../../features/boss/screens/advanced_boss_screen.dart';
import '../../features/leaderboard/screens/leaderboard_screen.dart';
import '../../features/achievements/screens/achievements_screen.dart';

// ============================================================================
// ROUTER CONFIGURATION
// ============================================================================

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Error: ${state.error}'),
    ),
  ),
  routes: [
    // ========================================================================
    // AUTHENTICATION ROUTES
    // ========================================================================

    GoRoute(
      path: '/login',
      name: 'login',
      builder: (BuildContext context, GoRouterState state) {
        // ✅ USE ALIAS TO AVOID CONFLICT
        return const login_screen.LoginScreen();
      },
    ),

    GoRoute(
      path: '/signup',
      name: 'signup',
      builder: (BuildContext context, GoRouterState state) {
        // ✅ USE ALIAS TO AVOID CONFLICT
        return const signup_screen.SignupScreen();
      },
    ),

    GoRoute(
      path: '/forgot-password',
      name: 'forgot-password',
      builder: (BuildContext context, GoRouterState state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Forgot Password')),
          body: const Center(
            child: Text('Forgot Password Screen - TODO'),
          ),
        );
      },
    ),

    // ========================================================================
    // MAIN APP ROUTES
    // ========================================================================

    GoRoute(
      path: '/',
      name: 'dashboard',
      builder: (BuildContext context, GoRouterState state) {
        return const DashboardScreen();
      },
    ),

    // ========================================================================
    // QUESTS ROUTES
    // ========================================================================

    GoRoute(
      path: '/quests/:questId/complete',
      name: 'quest-complete',
      builder: (BuildContext context, GoRouterState state) {
        final questId = state.pathParameters['questId']!;
        final title = state.uri.queryParameters['title'] ?? 'Quest';
        final memberId = state.uri.queryParameters['memberId'] ?? '';

        return QuestCompletionScreen(
          questId: questId,
          questTitle: title,
          memberId: memberId,
        );
      },
    ),

    GoRoute(
      path: '/quests/:questId/approve',
      name: 'quest-approve',
      builder: (BuildContext context, GoRouterState state) {
        final questId = state.pathParameters['questId']!;
        final title = state.uri.queryParameters['title'] ?? 'Quest';

        return QuestApprovalPanel(
          questId: questId,
          questTitle: title,
        );
      },
    ),

    // ========================================================================
    // SKILLS ROUTES
    // ========================================================================

    GoRoute(
      path: '/skills',
      name: 'skills',
      builder: (BuildContext context, GoRouterState state) {
        return const SkillsScreen();
      },
    ),

    // ========================================================================
    // BOSS ROUTES
    // ========================================================================

    GoRoute(
      path: '/boss',
      name: 'boss-basic',
      builder: (BuildContext context, GoRouterState state) {
        return const BossScreen();
      },
    ),

    GoRoute(
      path: '/boss/:familyId/advanced',
      name: 'boss-advanced',
      builder: (BuildContext context, GoRouterState state) {
        final familyId = state.pathParameters['familyId']!;

        return AdvancedBossScreen(
          familyId: familyId,
        );
      },
    ),

    GoRoute(
      path: '/leaderboard/:familyId',
      name: 'leaderboard',
      builder: (BuildContext context, GoRouterState state) {
        final familyId = state.pathParameters['familyId']!;

        return LeaderboardScreen(
          familyId: familyId,
        );
      },
    ),

    // ========================================================================
    // FAMILY ROUTES
    // ========================================================================

    GoRoute(
      path: '/family',
      name: 'family',
      builder: (BuildContext context, GoRouterState state) {
        return const FamilyScreen();
      },
    ),

    // ========================================================================
    // ACHIEVEMENTS ROUTES
    // ========================================================================

    GoRoute(
      path: '/achievements/:memberId',
      name: 'achievements',
      builder: (BuildContext context, GoRouterState state) {
        final memberId = state.pathParameters['memberId']!;

        return AchievementsScreen(
          memberId: memberId,
        );
      },
    ),

    // ========================================================================
    // SETTINGS ROUTES
    // ========================================================================

    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (BuildContext context, GoRouterState state) {
        return const SettingsScreen();
      },
    ),

    GoRoute(
      path: '/profile/:memberId',
      name: 'profile',
      builder: (BuildContext context, GoRouterState state) {
        final memberId = state.pathParameters['memberId']!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            centerTitle: true,
          ),
          body: Center(
            child: Text('Profile Page for $memberId - TODO'),
          ),
        );
      },
    ),

    // ========================================================================
    // PLACEHOLDER ROUTES (For future development)
    // ========================================================================

    GoRoute(
      path: '/not-found',
      name: 'not-found',
      builder: (BuildContext context, GoRouterState state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Page Not Found')),
          body: const Center(
            child: Text('This page does not exist'),
          ),
        );
      },
    ),
  ],

  // ============================================================================
  // REDIRECT LOGIC (For authentication flow)
  // ============================================================================

  redirect: (BuildContext context, GoRouterState state) {
    // TODO: Implement auth redirect logic
    // Example:
    // final bool loggedIn = _isUserLoggedIn();
    // final bool loggingIn = state.matchedLocation == '/login';
    //
    // if (!loggedIn) {
    //   return loggingIn ? null : '/login';
    // }
    //
    // if (loggingIn) {
    //   return '/';
    // }
    //
    // return null;

    return null;
  },
);

// ============================================================================
// HELPER FUNCTIONS FOR NAVIGATION
// ============================================================================

/// Navigate to login
void navigateToLogin(BuildContext context) {
  context.go('/login');
}

/// Navigate to dashboard
void navigateToDashboard(BuildContext context) {
  context.go('/');
}

/// Navigate to quest completion
void navigateToQuestCompletion(
  BuildContext context, {
  required String questId,
  required String questTitle,
  required String memberId,
}) {
  context.go(
    '/quests/$questId/complete?title=$questTitle&memberId=$memberId',
  );
}

/// Navigate to quest approval
void navigateToQuestApproval(
  BuildContext context, {
  required String questId,
  required String questTitle,
}) {
  context.go('/quests/$questId/approve?title=$questTitle');
}

/// Navigate to skills
void navigateToSkills(BuildContext context) {
  context.go('/skills');
}

/// Navigate to boss basic
void navigateToBoss(BuildContext context) {
  context.go('/boss');
}

/// Navigate to advanced boss
void navigateToAdvancedBoss(
  BuildContext context, {
  required String familyId,
}) {
  context.go('/boss/$familyId/advanced');
}

/// Navigate to leaderboard
void navigateToLeaderboard(
  BuildContext context, {
  required String familyId,
}) {
  context.go('/leaderboard/$familyId');
}

/// Navigate to family
void navigateToFamily(BuildContext context) {
  context.go('/family');
}

/// Navigate to achievements
void navigateToAchievements(
  BuildContext context, {
  required String memberId,
}) {
  context.go('/achievements/$memberId');
}

/// Navigate to settings
void navigateToSettings(BuildContext context) {
  context.go('/settings');
}

/// Navigate to profile
void navigateToProfile(
  BuildContext context, {
  required String memberId,
}) {
  context.go('/profile/$memberId');
}

/// Pop to previous route
void navigateBack(BuildContext context) {
  context.pop();
}