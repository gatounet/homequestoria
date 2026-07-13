import 'package:supabase_flutter/supabase_flutter.dart';

class QuestService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ============================================================================
  // GET QUESTS
  // ============================================================================

  /// Get all active quests for a family
  Future<List<Map<String, dynamic>>> getQuestsForFamily(String familyId) async {
    try {
      final response = await _supabase
          .from('quests')
          .select()
          .eq('family_id', familyId)
          .eq('is_active', true)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching quests: $e');
      return [];
    }
  }

  /// Get a single quest by ID
  Future<Map<String, dynamic>?> getQuestById(String questId) async {
    try {
      final response = await _supabase
          .from('quests')
          .select()
          .eq('id', questId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error fetching quest: $e');
      return null;
    }
  }

  /// Stream quests for real-time updates
  Stream<List<Map<String, dynamic>>> streamQuestsForFamily(
      String familyId) => _supabase
      .from('quests')
      .stream(primaryKey: ['id'])
      .map((list) {
        return (list as List<dynamic>)
            .where((item) {
              final quest = item as Map<String, dynamic>;
              return quest['family_id'] == familyId && 
                     quest['is_active'] == true;
            })
            .map((item) => item as Map<String, dynamic>)
            .toList();
        });

  // ============================================================================
  // CREATE QUEST
  // ============================================================================

  /// Create a new quest
  Future<Map<String, dynamic>?> createQuest({
    required String familyId,
    required String title,
    required String description,
    required int xpReward,
    String icon = '⭐',
    int difficulty = 1,
    String category = 'chore',
    String? requiredSkillId,
    bool recurring = false,
    String? recurringInterval,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('quests')
          .insert({
            'family_id': familyId,
            'title': title,
            'description': description,
            'icon': icon,
            'xp_reward': xpReward,
            'difficulty': difficulty,
            'category': category,
            'required_skill_id': requiredSkillId,
            'recurring': recurring,
            'recurring_interval': recurringInterval,
            'is_active': true,
            'created_by': userId,
          })
          .select()
          .single();

      print('✅ Quest created: $title');
      return response;
    } catch (e) {
      print('❌ Error creating quest: $e');
      return null;
    }
  }

  // ============================================================================
  // COMPLETE QUEST
  // ============================================================================

  /// Mark quest as completed
  Future<bool> completeQuest({
    required String questId,
    required String familyId,
    required String memberId,
  }) async {
    try {
      // Get quest details for XP reward
      final quest = await getQuestById(questId);
      if (quest == null) {
        throw Exception('Quest not found');
      }

      final xpReward = quest['xp_reward'] as int? ?? 100;

      // Create completion record
      final completionResponse = await _supabase
          .from('quest_completions')
          .insert({
            'quest_id': questId,
            'family_id': familyId,
            'completed_by': memberId,
            'xp_earned': xpReward,
            'status': 'pending',
            'completed_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      print('✅ Quest completion recorded');

      // Log to chronicle
      await _logQuestCompletion(
        familyId: familyId,
        memberId: memberId,
        questTitle: quest['title'] as String? ?? 'Quest',
        xpReward: xpReward,
      );

      return true;
    } catch (e) {
      print('❌ Error completing quest: $e');
      return false;
    }
  }

  // ============================================================================
  // APPROVE/REJECT QUEST
  // ============================================================================

  /// Approve a quest completion
  Future<bool> approveQuestCompletion({
    required String completionId,
    required String familyId,
    required String approverId,
  }) async {
    try {
      // Get completion details
      final completion = await _supabase
          .from('quest_completions')
          .select()
          .eq('id', completionId)
          .single();

      final memberId = completion['completed_by'] as String;
      final xpEarned = completion['xp_earned'] as int? ?? 100;

      // Update completion status
      await _supabase
          .from('quest_completions')
          .update({
            'status': 'approved',
            'approved_by': approverId,
            'approved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', completionId);

      // Add XP reward to member
      await _addXPToMember(memberId, xpEarned);

      // Log approval to chronicle
      await _logQuestApproved(
        familyId: familyId,
        memberId: memberId,
        approverId: approverId,
        xpReward: xpEarned,
      );

      print('✅ Quest completion approved');
      return true;
    } catch (e) {
      print('❌ Error approving quest: $e');
      return false;
    }
  }

  /// Reject a quest completion
  Future<bool> rejectQuestCompletion({
    required String completionId,
    required String approverId,
    String? reason,
  }) async {
    try {
      await _supabase
          .from('quest_completions')
          .update({
            'status': 'rejected',
            'approved_by': approverId,
            'approved_at': DateTime.now().toIso8601String(),
            'notes': reason,
          })
          .eq('id', completionId);

      print('✅ Quest completion rejected');
      return true;
    } catch (e) {
      print('❌ Error rejecting quest: $e');
      return false;
    }
  }

  // ============================================================================
  // GET COMPLETIONS
  // ============================================================================

  /// Get pending quest completions for a family
  Future<List<Map<String, dynamic>>> getPendingCompletions(
      String familyId) async {
    try {
      final response = await _supabase
          .from('quest_completions')
          .select('''
            id,
            quest_id,
            completed_by,
            xp_earned,
            completed_at,
            status,
            quests(title, description, icon, xp_reward),
            profiles:completed_by(display_name, email)
          ''')
          .eq('family_id', familyId)
          .eq('status', 'pending')
          .order('completed_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching pending completions: $e');
      return [];
    }
  }

  /// Get quest completion history
  Future<List<Map<String, dynamic>>> getCompletionHistory(
    String familyId, {
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from('quest_completions')
          .select('''
            id,
            quest_id,
            completed_by,
            xp_earned,
            completed_at,
            approved_at,
            status,
            quests(title, icon),
            profiles:completed_by(display_name)
          ''')
          .eq('family_id', familyId)
          .order('completed_at', ascending: false)
          .limit(limit);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching history: $e');
      return [];
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Add XP to a member
  Future<void> _addXPToMember(String memberId, int xpAmount) async {
    try {
      final profile = await _supabase
          .from('profiles')
          .select('total_xp, level')
          .eq('id', memberId)
          .single();

      final currentXP = profile['total_xp'] as int? ?? 0;
      final currentLevel = profile['level'] as int? ?? 1;
      final newXP = currentXP + xpAmount;
      
      // Level up every 1000 XP
      final newLevel = 1 + (newXP ~/ 1000);

      await _supabase
          .from('profiles')
          .update({
            'total_xp': newXP,
            'level': newLevel,
          })
          .eq('id', memberId);

      print('✅ XP added: +$xpAmount (Total: $newXP, Level: $newLevel)');

      // Log level up if leveled
      if (newLevel > currentLevel) {
        await _logLevelUp(memberId, newLevel);
      }
    } catch (e) {
      print('❌ Error adding XP: $e');
    }
  }

  /// Log quest completion to chronicle
  Future<void> _logQuestCompletion({
    required String familyId,
    required String memberId,
    required String questTitle,
    required int xpReward,
  }) async {
    try {
      await _supabase.from('chronicle').insert({
        'family_id': familyId,
        'member_id': memberId,
        'event_type': 'quest_completed',
        'title': '✅ $questTitle completed!',
        'description': 'Earned $xpReward XP',
        'metadata': {
          'xp_reward': xpReward,
          'quest_title': questTitle,
        },
      });
    } catch (e) {
      print('⚠️ Error logging to chronicle: $e');
    }
  }

  /// Log quest approval to chronicle
  Future<void> _logQuestApproved({
    required String familyId,
    required String memberId,
    required String approverId,
    required int xpReward,
  }) async {
    try {
      await _supabase.from('chronicle').insert({
        'family_id': familyId,
        'member_id': memberId,
        'event_type': 'quest_approved',
        'title': '👍 Quest approved!',
        'description': '$xpReward XP confirmed',
        'metadata': {
          'approved_by': approverId,
          'xp_reward': xpReward,
        },
      });
    } catch (e) {
      print('⚠️ Error logging approval: $e');
    }
  }

  /// Log level up to chronicle
  Future<void> _logLevelUp(String memberId, int newLevel) async {
    try {
      final profile = await _supabase
          .from('profiles')
          .select('family_id')
          .eq('id', memberId)
          .single();

      final familyId = profile['family_id'] as String?;
      if (familyId == null) return;

      await _supabase.from('chronicle').insert({
        'family_id': familyId,
        'member_id': memberId,
        'event_type': 'level_up',
        'title': '🎉 Reached Level $newLevel!',
        'description': 'Congratulations on leveling up!',
        'metadata': {
          'level': newLevel,
        },
      });
    } catch (e) {
      print('⚠️ Error logging level up: $e');
    }
  }
}
