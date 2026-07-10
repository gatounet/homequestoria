import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homequestoria/src/models/models.dart';

// ============================================================================
// SIMPLE UI STATE PROVIDERS
// ============================================================================

/// Loading state
final loadingProvider = StateProvider<bool>((ref) => false);

/// Error message
final errorMessageProvider = StateProvider<String?>((ref) => null);

/// Selected quest ID
final selectedQuestProvider = StateProvider<String?>((ref) => null);

/// Show reward animation
final showRewardAnimationProvider = StateProvider<bool>((ref) => false);

/// Last reward result
final lastRewardProvider = StateProvider<RewardResult?>((ref) => null);

// ============================================================================
// DUMMY DATA PROVIDERS (for demo mode)
// ============================================================================

/// Dummy quests
final questsProvider = FutureProvider<List<dynamic>>((ref) async {
  // TODO: Replace with actual Supabase call
  return [
    {'id': '1', 'title': 'Clean the house', 'xp': 100, 'gold': 50},
    {'id': '2', 'title': 'Do homework', 'xp': 150, 'gold': 75},
    {'id': '3', 'title': 'Walk the dog', 'xp': 80, 'gold': 40},
  ];
});

/// Dummy skills
final skillsProvider = FutureProvider<List<Skill>>((ref) async {
  // TODO: Replace with actual Supabase call
  return [
    Skill(
      id: '1',
      name: 'Cooking',
      description: 'Improve cooking skills',
      icon: '🍳',
      maxLevel: 10,
    ),
    Skill(
      id: '2',
      name: 'Cleaning',
      description: 'Improve cleaning skills',
      icon: '🧹',
      maxLevel: 10,
    ),
    Skill(
      id: '3',
      name: 'Gardening',
      description: 'Improve gardening skills',
      icon: '🌱',
      maxLevel: 10,
    ),
  ];
});

/// Dummy member progression
final memberProgressionProvider = StateProvider<MemberProgression?>((ref) {
  return MemberProgression(
    memberId: 'demo-user-1',
    level: 5,
    totalXp: 500,
    xpToNextLevel: 1000,
    gold: 250,
    questsCompleted: 10,
    totalSkillXp: 300,
  );
});

/// Dummy boss
final bossProvider = StateProvider<Boss?>((ref) {
  return Boss(
    id: 'boss-1',
    familyId: 'family-1',
    name: 'The Chaos Goblin',
    maxHp: 1000,
    currentHp: 750,
    imageUrl: null,
    defeatedAt: DateTime.now().add(const Duration(days: 30)),
    isActive: true,
  );
});

/// Dummy member skills
final memberSkillsProvider = FutureProvider<List<MemberSkill>>((ref) async {
  return [
    MemberSkill(
      id: '1',
      memberId: 'demo-user-1',
      skillId: '1',
      level: 3,
      xp: 150,
      xpNeeded: 300,
    ),
    MemberSkill(
      id: '2',
      memberId: 'demo-user-1',
      skillId: '2',
      level: 2,
      xp: 50,
      xpNeeded: 200,
    ),
  ];
});

/// Dummy family invitations
final familyInvitationsProvider = FutureProvider<List<FamilyInvitation>>((ref) async {
  return [
    FamilyInvitation(
      id: 'inv-1',
      familyId: 'family-1',
      invitedEmail: 'brother@example.com',
      role: FamilyRole.adventurer,
      status: 'pending',
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now(),
    ),
  ];
});

/// Dummy chronicle entries
final chronicleProvider = FutureProvider<List<Chronicle>>((ref) async {
  return [
    Chronicle(
      id: '1',
      familyId: 'family-1',
      type: 'quest_completed',
      title: 'Clean the house',
      description: 'Alice completed Clean the house',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Chronicle(
      id: '2',
      familyId: 'family-1',
      type: 'level_up',
      title: 'Alice reached level 5',
      description: 'Alice has leveled up!',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
});

// ============================================================================
// SERVICE PROVIDERS (for future implementation)
// ============================================================================

/// Quest service provider (placeholder)
final questServiceProvider = Provider<dynamic>((ref) {
  // TODO: Implement actual service
  return null;
});

/// Reward service provider (placeholder)
final rewardServiceProvider = Provider<dynamic>((ref) {
  // TODO: Implement actual service
  return null;
});

/// Boss service provider (placeholder)
final bossServiceProvider = Provider<dynamic>((ref) {
  // TODO: Implement actual service
  return null;
});

/// Skill service provider (placeholder)
final skillServiceProvider = Provider<dynamic>((ref) {
  // TODO: Implement actual service
  return null;
});

/// Invitation service provider (placeholder)
final invitationServiceProvider = Provider<dynamic>((ref) {
  // TODO: Implement actual service
  return null;
});
