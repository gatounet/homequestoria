import 'package:supabase_flutter/supabase_flutter.dart';

class QuestAssignmentService {
  final supabase = Supabase.instance.client;

  // ============================================================================
  // ASSIGN QUEST TO AVENTURIER
  // ============================================================================

  Future<void> assignQuestToAventurier(String questId, String userId) async {
    try {
      print('🔵 Assigning quest to aventurier: $questId → $userId');

      final assignedBy = supabase.auth.currentUser?.id;
      if (assignedBy == null) {
        throw Exception('User not authenticated');
      }

      await supabase.from('quest_assignments').insert({
        'quest_id': questId,
        'user_id': userId,
        'assigned_by': assignedBy,
        'status': 'assigned',
      });

      print('✅ Quest assigned successfully');
    } catch (e) {
      print('❌ Error assigning quest: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GET USER'S ASSIGNED QUESTS
  // ============================================================================

  Future<List<Map<String, dynamic>>> getUserAssignedQuests(String userId) async {
    try {
      final response = await supabase
          .from('quest_assignments')
          .select('''
            *,
            quests:quest_id(id, name, description, domain_id, xp_reward),
            domains:quests(domain_id)(id, name, icon)
          ''')
          .eq('user_id', userId)
          .eq('status', 'assigned')
          .order('assigned_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting assigned quests: $e');
      return [];
    }
  }

  // ============================================================================
  // UPDATE QUEST STATUS
  // ============================================================================

  Future<void> updateQuestStatus(String assignmentId, String status) async {
    try {
      print('🔵 Updating quest status to: $status');

      final updateData = {'status': status};

      if (status == 'in_progress') {
        updateData['started_at'] = DateTime.now().toIso8601String();
      } else if (status == 'completed') {
        updateData['completed_at'] = DateTime.now().toIso8601String();
      }

      await supabase
          .from('quest_assignments')
          .update(updateData)
          .eq('id', assignmentId);

      print('✅ Quest status updated successfully');
    } catch (e) {
      print('❌ Error updating quest status: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GET QUEST ASSIGNMENTS (FOR GARDIEN)
  // ============================================================================

  Future<List<Map<String, dynamic>>> getQuestAssignments(String questId) async {
    try {
      final response = await supabase
          .from('quest_assignments')
          .select('''
            *,
            profiles:user_id(id, email, display_name, level)
          ''')
          .eq('quest_id', questId)
          .order('assigned_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting quest assignments: $e');
      return [];
    }
  }

  // ============================================================================
  // CANCEL ASSIGNMENT
  // ============================================================================

  Future<void> cancelAssignment(String assignmentId) async {
    try {
      print('🔵 Cancelling assignment: $assignmentId');

      await supabase
          .from('quest_assignments')
          .update({'status': 'cancelled'})
          .eq('id', assignmentId);

      print('✅ Assignment cancelled successfully');
    } catch (e) {
      print('❌ Error cancelling assignment: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GET ASSIGNMENT DETAILS
  // ============================================================================

  Future<Map<String, dynamic>?> getAssignmentDetails(String assignmentId) async {
    try {
      final response = await supabase
          .from('quest_assignments')
          .select('''
            *,
            profiles:user_id(id, email, display_name),
            quests:quest_id(id, name, description, xp_reward)
          ''')
          .eq('id', assignmentId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error getting assignment details: $e');
      return null;
    }
  }

  // ============================================================================
  // COUNT ASSIGNED QUESTS FOR USER
  // ============================================================================

  Future<int> countAssignedQuests(String userId) async {
    try {
      final response = await supabase
          .from('quest_assignments')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'assigned');

      return response.length;
    } catch (e) {
      print('❌ Error counting assigned quests: $e');
      return 0;
    }
  }
}
