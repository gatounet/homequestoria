import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class FamilyService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get user's family
  Future<Map<String, dynamic>?> getFamily(String memberId) async {
    try {
      // Get member's family ID first
      final memberResponse = await _supabase
          .from('profiles')
          .select('family_id')
          .eq('id', memberId)
          .single();

      final familyId = memberResponse['family_id'] as String?;
      if (familyId == null) return null;

      // Get family details
      final response = await _supabase
          .from('families')
          .select()
          .eq('id', familyId)
          .single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error fetching family: $e');
      return null;
    }
  }

  /// Get family members
  Future<List<Map<String, dynamic>>> getFamilyMembers(String familyId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('''
            id,
            display_name,
            role,
            level,
            total_xp,
            avatar_url,
            created_at
          ''')
          .eq('family_id', familyId)
          .order('created_at', ascending: true);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching family members: $e');
      return [];
    }
  }

  /// Create family
  Future<String?> createFamily({
    required String ownerId,
    required String name,
    String? description,
  }) async {
    try {
      final response = await _supabase
          .from('families')
          .insert({
            'name': name,
            'description': description,
            'owner_id': ownerId,
          })
          .select()
          .single();

      final familyId = response['id'] as String;

      // Update owner profile
      await _supabase
          .from('profiles')
          .update({'family_id': familyId})
          .eq('id', ownerId);

      return familyId;
    } catch (e) {
      print('❌ Error creating family: $e');
      return null;
    }
  }

  /// Send family invitation
  Future<bool> inviteMember({
    required String familyId,
    required String invitedBy,
    required String invitedEmail,
    required String role,
  }) async {
    try {
      final expiresAt =
          DateTime.now().add(const Duration(days: 7)).toIso8601String();

      await _supabase.from('family_invitations').insert({
        'family_id': familyId,
        'invited_by': invitedBy,
        'invited_email': invitedEmail,
        'role': role,
        'status': 'pending',
        'expires_at': expiresAt,
      });

      return true;
    } catch (e) {
      print('❌ Error sending invitation: $e');
      return false;
    }
  }

  /// Get pending invitations for family
  Future<List<FamilyInvitation>> getPendingInvitations(
      String familyId) async {
    try {
      final response = await _supabase
          .from('family_invitations')
          .select()
          .eq('family_id', familyId)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) {
            final data = item as Map<String, dynamic>;
            return FamilyInvitation(
              id: data['id'] as String,
              familyId: familyId,
              invitedEmail: data['invited_email'] as String,
              role: FamilyRole.adventurer, // Parse from role string
              status: data['status'] as String,
              expiresAt: DateTime.parse(data['expires_at'] as String),
              createdAt: DateTime.parse(data['created_at'] as String),
            );
          })
          .toList();
    } catch (e) {
      print('❌ Error fetching invitations: $e');
      return [];
    }
  }

  /// Accept invitation
  Future<bool> acceptInvitation({
    required String invitationId,
    required String userId,
    required String familyId,
  }) async {
    try {
      // Update invitation
      await _supabase
          .from('family_invitations')
          .update({
            'status': 'accepted',
            'accepted_by': userId,
          })
          .eq('id', invitationId);

      // Add user to family
      await _supabase
          .from('profiles')
          .update({'family_id': familyId})
          .eq('id', userId);

      return true;
    } catch (e) {
      print('❌ Error accepting invitation: $e');
      return false;
    }
  }

  /// Reject invitation
  Future<bool> rejectInvitation(String invitationId) async {
    try {
      await _supabase
          .from('family_invitations')
          .update({'status': 'declined'})
          .eq('id', invitationId);

      return true;
    } catch (e) {
      print('❌ Error rejecting invitation: $e');
      return false;
    }
  }

  /// Stream family members (real-time)
  Stream<List<Map<String, dynamic>>> streamFamilyMembers(String familyId) {
    return _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .map((list) {
          return (list as List<dynamic>)
              .map((item) => item as Map<String, dynamic>)
              .toList();
        });
  }
}
