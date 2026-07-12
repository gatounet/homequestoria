import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class RewardService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Calculate reward for completed quest
  Future<RewardResult?> calculateReward({
    required String questId,
    required String memberId,
    required String completionId,
  }) async {
    try {
      // Get quest details
      final questResponse = await _supabase
          .from('quests')
          .select()
          .eq('id', questId)
          .single();

      final xpReward = questResponse['xp_reward'] as int;
      final goldReward = questResponse['gold_reward'] as int;

      // Get member current level and XP
      final memberResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', memberId)
          .single();

      final currentLevel = memberResponse['level'] as int;
      final currentXp = memberResponse['total_xp'] as int;
      final newTotalXp = currentXp + xpReward;

      // Calculate if level up (simple: 1000 XP per level)
      final xpPerLevel = 1000;
      final newLevel = (newTotalXp / xpPerLevel).floor() + 1;
      final isLevelUp = newLevel > currentLevel;

      // Update member progression
      await _supabase
          .from('profiles')
          .update({
            'total_xp': newTotalXp,
            'gold': memberResponse['gold'] + goldReward,
            if (isLevelUp) 'level': newLevel,
          })
          .eq('id', memberId);

      // Create reward record
      await _supabase.from('rewards').insert({
        'member_id': memberId,
        'family_id': memberResponse['family_id'],
        'quest_completion_id': completionId,
        'xp_awarded': xpReward,
        'gold_awarded': goldReward,
        'skill_xp_awarded': {},
        'is_level_up': isLevelUp,
        'new_level': isLevelUp ? newLevel : null,
      });

      return RewardResult(
        xpAwarded: xpReward,
        goldAwarded: goldReward,
        skillXpAwarded: {},
        bossDamageDealt: 0,
        isLevelUp: isLevelUp,
        newLevel: isLevelUp ? newLevel : null,
      );
    } catch (e) {
      print('❌ Error calculating reward: $e');
      return null;
    }
  }

  /// Get member progression
  Future<MemberProgression?> getMemberProgression(String memberId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', memberId)
          .single();

      return MemberProgression(
        memberId: memberId,
        level: response['level'] as int,
        totalXp: response['total_xp'] as int,
        xpToNextLevel: 1000, // Simple calculation
        gold: response['gold'] as int,
        questsCompleted: response['quests_completed'] as int,
        totalSkillXp: 0,
      );
    } catch (e) {
      print('❌ Error fetching progression: $e');
      return null;
    }
  }

  /// Stream member progression (real-time)
  Stream<MemberProgression?> streamMemberProgression(String memberId) {
    return _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', memberId)
        .map((list) {
          if (list.isEmpty) return null;
          final data = list.first as Map<String, dynamic>;
          return MemberProgression(
            memberId: memberId,
            level: data['level'] as int,
            totalXp: data['total_xp'] as int,
            xpToNextLevel: 1000,
            gold: data['gold'] as int,
            questsCompleted: data['quests_completed'] as int,
            totalSkillXp: 0,
          );
        });
  }

  /// Get recent rewards
  Future<List<dynamic>> getRecentRewards(String familyId, {int limit = 10}) async {
    try {
      final response = await _supabase
          .from('rewards')
          .select('''
            id,
            member:profiles(id, display_name),
            xp_awarded,
            gold_awarded,
            is_level_up,
            new_level,
            created_at
          ''')
          .eq('family_id', familyId)
          .order('created_at', ascending: false)
          .limit(limit);

      return response as List<dynamic>;
    } catch (e) {
      print('❌ Error fetching rewards: $e');
      return [];
    }
  }
}
