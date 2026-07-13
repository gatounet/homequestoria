import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/dashboard/screens/enhanced_dashboard_screen.dart' as dashboard_phase7;
import '../../features/quests/screens/quest_approval_panel.dart';
import '../../features/quests/screens/quest_completion_screen.dart';
import '../../features/quests/screens/quests_screen.dart';
import '../../features/quests/screens/quests_screen_phase7.dart' as quests_phase7;
import '../../features/family/screens/family_screen.dart';
import '../../features/family/screens/family_members_screen.dart';
import '../../features/boss/screens/boss_screen.dart';
import '../../features/boss/screens/advanced_boss_screen.dart';
import '../../features/leaderboard/screens/leaderboard_screen.dart';
import '../../features/achievements/screens/achievements_screen.dart';
import '../../features/skills/screens/skills_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/profile/screens/adventurer_profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      name: 'signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    // Phase 7 - New Dashboard with family
    GoRoute(
      path: '/dashboard/family/:familyId',
      name: 'dashboard_phase7',
      builder: (context, state) {
        final familyId = state.pathParameters['familyId'] ?? '';
        return dashboard_phase7.EnhancedDashboardScreen(familyId: familyId);
      },
    ),
    // Phase 2 - Basic Quests Screen
    GoRoute(
      path: '/quests',
      name: 'quests',
      builder: (context, state) => const QuestsScreen(),
    ),
    // Phase 7 - Advanced Quests Screen
    GoRoute(
      path: '/quests/:familyId',
      name: 'quests_phase7',
      builder: (context, state) {
        final familyId = state.pathParameters['familyId'] ?? '';
        return quests_phase7.QuestsScreenPhase7(familyId: familyId);
      },
    ),
    GoRoute(
      path: '/quests/:questId/complete',
      name: 'quest_complete',
      builder: (context, state) {
        final questId = state.pathParameters['questId'] ?? '';
        final questTitle = state.uri.queryParameters['title'] ?? 'Quest';
        final memberId = state.uri.queryParameters['memberId'] ?? 'unknown';
        return QuestCompletionScreen(
          questId: questId,
          questTitle: questTitle,
          memberId: memberId,
        );
      },
    ),
    GoRoute(
      path: '/quests/:questId/approve',
      name: 'quest_approve',
      builder: (context, state) {
        final questId = state.pathParameters['questId'] ?? '';
        final questTitle = state.uri.queryParameters['title'] ?? 'Quest';
        return QuestApprovalPanel(
          questId: questId,
          questTitle: questTitle,
        );
      },
    ),
    GoRoute(
      path: '/family',
      name: 'family',
      builder: (context, state) => const FamilyScreen(),
    ),
    GoRoute(
      path: '/family/:familyId/members',
      name: 'family_members',
      builder: (context, state) {
        final familyId = state.pathParameters['familyId'] ?? '';
        return FamilyMembersScreen(familyId: familyId);
      },
    ),
    GoRoute(
      path: '/boss',
      name: 'boss',
      builder: (context, state) => const BossScreen(),
    ),
    GoRoute(
      path: '/boss/:familyId/advanced',
      name: 'boss_advanced',
      builder: (context, state) {
        final familyId = state.pathParameters['familyId'] ?? '';
        return AdvancedBossScreen(familyId: familyId);
      },
    ),
    GoRoute(
      path: '/leaderboard/:familyId',
      name: 'leaderboard',
      builder: (context, state) {
        final familyId = state.pathParameters['familyId'] ?? '';
        return LeaderboardScreen(familyId: familyId);
      },
    ),
    GoRoute(
      path: '/achievements/:memberId',
      name: 'achievements',
      builder: (context, state) {
        final memberId = state.pathParameters['memberId'] ?? '';
        return AchievementsScreen(memberId: memberId);
      },
    ),
    GoRoute(
      path: '/skills',
      name: 'skills',
      builder: (context, state) => const SkillsScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => const AdventurerProfileScreen(),
    ),
    GoRoute(
      path: '/profile/:memberId',
      name: 'profile_member',
      builder: (context, state) {
        final memberId = state.pathParameters['memberId'] ?? '';
        return const AdventurerProfileScreen();
      },
    ),
  ],
);

// Helper navigation functions
void navigateToFamilyDashboard(BuildContext context, {required String familyId}) {
  GoRouter.of(context).pushNamed('dashboard_phase7', pathParameters: {'familyId': familyId});
}

void navigateToQuestsManagement(BuildContext context, {required String familyId}) {
  GoRouter.of(context).pushNamed('quests_phase7', pathParameters: {'familyId': familyId});
}

void navigateToFamilyMembers(BuildContext context, {required String familyId}) {
  GoRouter.of(context).pushNamed('family_members', pathParameters: {'familyId': familyId});
}

void navigateToCurrentProfile(BuildContext context) {
  GoRouter.of(context).pushNamed('profile');
}