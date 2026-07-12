import 'package:supabase_flutter/supabase_flutter.dart';

class AchievementsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Achievement definitions
  static const List<Map<String, dynamic>> achievements = [
    // Quests
    {
      'id': 'first_quest',
      'name': 'First Quest',
      'description': 'Complete your first quest',
      'icon': '⚔️',
      'reward_xp': 100,
    },
    {
      'id': 'quest_master',
      'name': 'Quest Master',
      'description': 'Complete 50 quests',
      'icon': '👑',
      'reward_xp': 500,
    },
    {
      'id': 'quest_legend',
      'name': 'Quest Legend',
      'description': 'Complete 100 quests',
      'icon': '⭐',
      'reward_xp': 1000,
    },

    // Level
    {
      'id': 'level_5',
      'name': 'Rising Hero',
      'description': 'Reach level 5',
      'icon': '📈',
      'reward_xp': 200,
    },
    {
      'id': 'level_10',
      'name': 'Legendary Hero',
      'description': 'Reach level 10',
      'icon': '🏆',
      'reward_xp': 500,
    },

    // Skills
    {
      'id': 'skill_master',
      'name': 'Skill Master',
      'description': 'Reach level 5 in any skill',
      'icon': '🎯',
      'reward_xp': 300,
    },
    {
      'id': 'skill_legend',
      'name': 'Skill Legend',
      'description': 'Reach level 10 in 3 skills',
      'icon': '✨',
      'reward_xp': 1000,
    },

    // Boss
    {
      'id': 'first_boss_hit',
      'name': 'Boss Slayer',
      'description': 'Deal 100 damage to boss',
      'icon': '⚔️',
      'reward_xp': 250,
    },
    {
      'id': 'boss_destroyer',
      'name': 'Boss Destroyer',
      'description': 'Deal 1000 damage to boss',
      'icon': '💥',
      'reward_xp': 750,
    },

    // Family
    {
      'id': 'first_invite',
      'name': 'Family Builder',
      'description': 'Invite first family member',
      'icon': '👨‍👩‍👧',
      'reward_xp': 100,
    },
    {
      'id': 'full_family',
      'name': 'Full House',
      'description': 'Have 5 family members',
      'icon': '🏠',
      'reward_xp': 500,
    },
  ];

  /// Check if achievement should be unlocked
  Future<bool> checkAndUnlockAchievement({
    required String memberId,
    required String achievementId,
    required String familyId,
  }) async {
    try {
      // Check if already unlocked
      final existing = await _supabase
          .from('achievements_unlocked')
          .select()
          .eq('member_id', memberId)
          .eq('achievement_id', achievementId)
          .maybeSingle();

      if (existing != null) return false; // Already unlocked

      // Unlock achievement
      final achievement = achievements.firstWhere(
        (a) => a['id'] == achievementId,
        orElse: () => {},
      );

      if (achievement.isEmpty) return false;

      await _supabase.from('achievements_unlocked').insert({
        'member_id': memberId,
        'family_id': familyId,
        'achievement_id': achievementId,
        'unlocked_at': DateTime.now().toIso8601String(),
      });

      // Award XP
      final rewardXp = achievement['reward_xp'] as int;
      await _supabase
          .from('profiles')
          .update({
            'total_xp': _supabase.raw(
              'total_xp + $rewardXp',
            ),
          })
          .eq('id', memberId);

      return true;
    } catch (e) {
      print('❌ Error unlocking achievement: $e');
      return false;
    }
  }

  /// Get member's unlocked achievements
  Future<List<Map<String, dynamic>>> getUnlockedAchievements(
    String memberId,
  ) async {
    try {
      final response = await _supabase
          .from('achievements_unlocked')
          .select()
          .eq('member_id', memberId)
          .order('unlocked_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) {
            final data = item as Map<String, dynamic>;
            final achievement = achievements.firstWhere(
              (a) => a['id'] == data['achievement_id'],
              orElse: () => {},
            );
            return {...data, ...achievement};
          })
          .toList();
    } catch (e) {
      print('❌ Error fetching achievements: $e');
      return [];
    }
  }

  /// Get all available achievements
  List<Map<String, dynamic>> getAllAchievements() {
    return achievements;
  }

  /// Get achievement progress
  Future<Map<String, dynamic>> getAchievementProgress(
    String memberId,
    String familyId,
  ) async {
    try {
      // Get member stats
      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', memberId)
          .single();

      final questsCompleted = profile['quests_completed'] as int;
      final level = profile['level'] as int;
      final totalXp = profile['total_xp'] as int;

      // Count unlocked achievements
      final unlocked = await _supabase
          .from('achievements_unlocked')
          .select('id')
          .eq('member_id', memberId);

      return {
        'total_achievements': achievements.length,
        'unlocked_count': (unlocked as List).length,
        'progress_percent': ((unlocked as List).length / achievements.length * 100).toInt(),
        'quests_completed': questsCompleted,
        'level': level,
        'total_xp': totalXp,
      };
    } catch (e) {
      print('❌ Error fetching progress: $e');
      return {};
    }
  }
}
