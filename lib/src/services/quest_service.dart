import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class QuestService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get all active quests for family
  Future<List<dynamic>> getQuests(String familyId) async {
    try {
      final response = await _supabase
          .from('quests')
          .select()
          .eq('family_id', familyId)
          .eq('status', 'active')
          .order('created_at', ascending: false);

      return response as List<dynamic>;
    } catch (e) {
      print('❌ Error fetching quests: $e');
      return [];
    }
  }

  /// Get single quest by ID
  Future<Map<String, dynamic>?> getQuestById(String questId) async {
    try {
      final response = await _supabase
          .from('quests')
          .select()
          .eq('id', questId)
          .single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error fetching quest: $e');
      return null;
    }
  }

  /// Create new quest
  Future<bool> createQuest({
    required String familyId,
    required String title,
    required String description,
    required int xpReward,
    required int goldReward,
    required String icon,
  }) async {
    try {
      await _supabase.from('quests').insert({
        'family_id': familyId,
        'title': title,
        'description': description,
        'xp_reward': xpReward,
        'gold_reward': goldReward,
        'icon': icon,
        'status': 'active',
      });

      return true;
    } catch (e) {
      print('❌ Error creating quest: $e');
      return false;
    }
  }

  /// Complete a quest
  Future<String?> completeQuest({
    required String questId,
    required String memberId,
    String? note,
    List<int>? photoBytes,
  }) async {
    try {
      // Get quest details first
      final quest = await getQuestById(questId);
      if (quest == null) return null;

      final familyId = quest['family_id'] as String;

      // Upload photo if provided
      String? photoUrl;
      if (photoBytes != null) {
        final filename = 'quest_photos/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage
            .from('quest_photos')
            .uploadBinary(filename, photoBytes);

        photoUrl = _supabase.storage
            .from('quest_photos')
            .getPublicUrl(filename);
      }

      // Create completion record
      final response = await _supabase
          .from('quest_completions')
          .insert({
            'quest_id': questId,
            'completed_by': memberId,
            'family_id': familyId,
            'photo_url': photoUrl,
            'note': note,
            'status': 'pending',
          })
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      print('❌ Error completing quest: $e');
      return null;
    }
  }

  /// Get pending completions for family
  Future<List<dynamic>> getPendingCompletions(String familyId) async {
    try {
      final response = await _supabase
          .from('quest_completions')
          .select('''
            id,
            quest:quests(id, title, xp_reward, gold_reward),
            completed_by:profiles(id, display_name),
            note,
            photo_url,
            created_at
          ''')
          .eq('family_id', familyId)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return response as List<dynamic>;
    } catch (e) {
      print('❌ Error fetching pending completions: $e');
      return [];
    }
  }

  /// Approve quest completion
  Future<bool> approveCompletion({
    required String completionId,
    required String approvedBy,
    String? approvalNote,
  }) async {
    try {
      await _supabase
          .from('quest_completions')
          .update({
            'status': 'approved',
            'approved_by': approvedBy,
            'approval_note': approvalNote,
            'approved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', completionId);

      return true;
    } catch (e) {
      print('❌ Error approving completion: $e');
      return false;
    }
  }

  /// Reject quest completion
  Future<bool> rejectCompletion({
    required String completionId,
    String? reason,
  }) async {
    try {
      await _supabase
          .from('quest_completions')
          .update({
            'status': 'rejected',
            'approval_note': reason,
          })
          .eq('id', completionId);

      return true;
    } catch (e) {
      print('❌ Error rejecting completion: $e');
      return false;
    }
  }

  /// Stream quest completions (real-time)
  Stream<List<dynamic>> streamQuestCompletions(String familyId) {
    return _supabase
        .from('quest_completions')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .map((list) => list as List<dynamic>);
  }
}
