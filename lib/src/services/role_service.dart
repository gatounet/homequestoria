import 'package:supabase_flutter/supabase_flutter.dart';

class RoleService {
  final supabase = Supabase.instance.client;

  // ============================================================================
  // GET USER ROLE
  // ============================================================================

  Future<String?> getUserRole(String familyId, String userId) async {
    try {
      final response = await supabase
          .from('family_members')
          .select('role')
          .eq('family_id', familyId)
          .eq('user_id', userId)
          .single();

      return response['role'] as String?;
    } catch (e) {
      print('❌ Error getting user role: $e');
      return null;
    }
  }

  // ============================================================================
  // GET FAMILY MEMBERS
  // ============================================================================

  Future<List<Map<String, dynamic>>> getFamilyMembers(String familyId) async {
    try {
      final response = await supabase
          .from('family_members')
          .select('*, profiles:user_id(id, email, display_name, level)')
          .eq('family_id', familyId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting family members: $e');
      return [];
    }
  }

  // ============================================================================
  // INVITE AVENTURIER
  // ============================================================================

  Future<String> inviteAventurier(String familyId, String? email) async {
    try {
      // Generate invitation code
      final code = 'AVE${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      // Insert invitation
      await supabase.from('family_members').insert({
        'family_id': familyId,
        'user_id': null, // Sera rempli quand l'aventurier accepte
        'role': 'AVENTURIER',
        'invitation_code': code,
        'invited_by': supabase.auth.currentUser?.id,
      });

      print('✅ Aventurier invited with code: $code');
      return code;
    } catch (e) {
      print('❌ Error inviting aventurier: $e');
      rethrow;
    }
  }

  // ============================================================================
  // UPDATE MEMBER ROLE
  // ============================================================================

  Future<void> updateMemberRole(String familyId, String userId, String role) async {
    try {
      await supabase
          .from('family_members')
          .update({'role': role})
          .eq('family_id', familyId)
          .eq('user_id', userId);

      print('✅ Member role updated to: $role');
    } catch (e) {
      print('❌ Error updating member role: $e');
      rethrow;
    }
  }

  // ============================================================================
  // REMOVE MEMBER
  // ============================================================================

  Future<void> removeMember(String familyId, String userId) async {
    try {
      await supabase
          .from('family_members')
          .delete()
          .eq('family_id', familyId)
          .eq('user_id', userId);

      print('✅ Member removed from family');
    } catch (e) {
      print('❌ Error removing member: $e');
      rethrow;
    }
  }

  // ============================================================================
  // ACCEPT INVITATION
  // ============================================================================

  Future<void> acceptInvitation(String invitationCode) async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await supabase
          .from('family_members')
          .update({
            'user_id': userId,
            'joined_at': DateTime.now().toIso8601String(),
          })
          .eq('invitation_code', invitationCode)
          .eq('user_id', null);

      print('✅ Invitation accepted');
    } catch (e) {
      print('❌ Error accepting invitation: $e');
      rethrow;
    }
  }

  // ============================================================================
  // CHECK IF USER IS GARDIEN
  // ============================================================================

  Future<bool> isGardien(String familyId, String userId) async {
    try {
      final role = await getUserRole(familyId, userId);
      return role == 'GARDIEN';
    } catch (e) {
      return false;
    }
  }

  // ============================================================================
  // GET GARDIENS OF FAMILY
  // ============================================================================

  Future<List<Map<String, dynamic>>> getGardiens(String familyId) async {
    try {
      final response = await supabase
          .from('family_members')
          .select('*, profiles:user_id(id, email, display_name)')
          .eq('family_id', familyId)
          .eq('role', 'GARDIEN');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting gardiens: $e');
      return [];
    }
  }
}
