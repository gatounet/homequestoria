import 'package:supabase_flutter/supabase_flutter.dart';

class ChronicleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get recent family activity - NO PROFILES QUERY to avoid RLS recursion
  Future<List<Map<String, dynamic>>> getFamilyChronicle(
    String familyId, {
    int limit = 20,
  }) async {
    try {
      // ✅ SIMPLIFIED: Just get chronicle data, no profiles join
      final response = await _supabase
          .from('chronicle')
          .select('''
            id,
            event_type,
            title,
            description,
            metadata,
            member_id,
            created_at
          ''')
          .eq('family_id', familyId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching chronicle: $e');
      rethrow;
    }
  }

  /// Stream family activity (real-time) - NO PROFILES QUERY
  Stream<List<Map<String, dynamic>>> streamFamilyChronicle(String familyId) {
    return _supabase
        .from('chronicle')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .order('created_at', ascending: false)
        .limit(20)
        .map((list) {
          return (list as List<dynamic>)
              .map((item) => item as Map<String, dynamic>)
              .toList();
        });
  }

  /// Add event to chronicle
  /// memberId can be null for family-wide events (boss defeated, new quest added, etc.)
  Future<bool> addChronicleEvent({
    required String familyId,
    String? memberId,
    required String eventType,
    required String title,
    String? description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _supabase.from('chronicle').insert({
        'family_id': familyId,
        'member_id': memberId,
        'event_type': eventType,
        'title': title,
        'description': description,
        'metadata': metadata ?? {},
      });

      return true;
    } catch (e) {
      print('❌ Error adding chronicle event: $e');
      rethrow;
    }
  }

  /// Log quest completion
  Future<bool> logQuestCompletion({
    required String familyId,
    required String memberId,
    required String memberName,
    required String questTitle,
    required int xpReward,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: memberId,
      eventType: 'quest_completed',
      title: '${memberName} completed ${questTitle}!',
      description: 'Earned $xpReward XP',
      metadata: {
        'xp_reward': xpReward,
        'quest_title': questTitle,
        'member_name': memberName,
      },
    );
  }

  /// Log level up
  Future<bool> logLevelUp({
    required String familyId,
    required String memberId,
    required String memberName,
    required int newLevel,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: memberId,
      eventType: 'level_up',
      title: '${memberName} reached Level $newLevel!',
      description: 'Congratulations!',
      metadata: {
        'level': newLevel,
        'member_name': memberName,
      },
    );
  }

  /// Log achievement unlock
  Future<bool> logAchievementUnlock({
    required String familyId,
    required String memberId,
    required String memberName,
    required String achievementName,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: memberId,
      eventType: 'achievement',
      title: '${memberName} unlocked ${achievementName}!',
      description: 'Achievement unlocked!',
      metadata: {
        'achievement': achievementName,
        'member_name': memberName,
      },
    );
  }

  /// Log boss defeated (family-wide event, no specific member)
  Future<bool> logBossDefeated({
    required String familyId,
    required String bossName,
    required int totalDamage,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: null,
      eventType: 'boss_defeated',
      title: '👑 $bossName defeated!',
      description: 'The family dealt $totalDamage damage in total',
      metadata: {
        'boss_name': bossName,
        'total_damage': totalDamage,
      },
    );
  }

  /// Log new quest added (system event, no specific member)
  Future<bool> logNewQuestAdded({
    required String familyId,
    required String questTitle,
    required int xpReward,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: null,
      eventType: 'quest_added',
      title: '📋 New quest: $questTitle',
      description: 'Worth $xpReward XP',
      metadata: {
        'quest_title': questTitle,
        'xp_reward': xpReward,
      },
    );
  }

  /// Log new boss added (system event, no specific member)
  Future<bool> logNewBossAdded({
    required String familyId,
    required String bossName,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: null,
      eventType: 'boss_added',
      title: '👹 New boss appeared: $bossName',
      description: 'A new challenge has arrived!',
      metadata: {
        'boss_name': bossName,
      },
    );
  }

  /// Log skill upgraded
  Future<bool> logSkillUpgraded({
    required String familyId,
    required String memberId,
    required String memberName,
    required String skillName,
    required int newLevel,
  }) async {
    return await addChronicleEvent(
      familyId: familyId,
      memberId: memberId,
      eventType: 'skill_upgraded',
      title: '${memberName} upgraded $skillName to level $newLevel!',
      description: 'Keep improving!',
      metadata: {
        'skill_name': skillName,
        'skill_level': newLevel,
        'member_name': memberName,
      },
    );
  }
}
