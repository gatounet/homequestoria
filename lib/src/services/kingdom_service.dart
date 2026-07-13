import 'package:supabase_flutter/supabase_flutter.dart';

class KingdomService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ============================================================================
  // KINGDOMS
  // ============================================================================

  /// Create a kingdom for a family
  Future<Map<String, dynamic>?> createKingdom({
    required String familyId,
    required String name,
    String description = '',
    String icon = '🏰',
  }) async {
    try {
      final response = await _supabase
          .from('kingdoms')
          .insert({
            'family_id': familyId,
            'name': name,
            'description': description,
            'icon': icon,
          })
          .select()
          .single();

      print('✅ Kingdom created: $name');
      return response;
    } catch (e) {
      print('❌ Error creating kingdom: $e');
      return null;
    }
  }

  /// Get family's kingdom
  Future<Map<String, dynamic>?> getFamilyKingdom(String familyId) async {
    try {
      final response = await _supabase
          .from('kingdoms')
          .select()
          .eq('family_id', familyId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error fetching kingdom: $e');
      return null;
    }
  }

  /// Stream family's kingdom
  Stream<Map<String, dynamic>?> streamFamilyKingdom(String familyId) => _supabase
        .from('kingdoms')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .map((list) {
          if (list.isEmpty) return null;
          return list.first as Map<String, dynamic>;
        });

  // ============================================================================
  // DOMAINS
  // ============================================================================

  /// Create a domain in a kingdom
  Future<Map<String, dynamic>?> createDomain({
    required String kingdomId,
    required String familyId,
    required String name,
    String description = '',
    String icon = '🌳',
    String regionType = 'forest',
    int levelRequirement = 1,
    bool mercenaryAccess = true,
  }) async {
    try {
      final response = await _supabase
          .from('domains')
          .insert({
            'kingdom_id': kingdomId,
            'family_id': familyId,
            'name': name,
            'description': description,
            'icon': icon,
            'region_type': regionType,
            'level_requirement': levelRequirement,
            'mercenary_access': mercenaryAccess,
          })
          .select()
          .single();

      print('✅ Domain created: $name');
      return response;
    } catch (e) {
      print('❌ Error creating domain: $e');
      return null;
    }
  }

  /// Get all domains in a kingdom
  Future<List<Map<String, dynamic>>> getKingdomDomains(
      String kingdomId) async {
    try {
      final response = await _supabase
          .from('domains')
          .select()
          .eq('kingdom_id', kingdomId)
          .order('created_at', ascending: true);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching domains: $e');
      return [];
    }
  }

  /// Stream domains in real-time
  Stream<List<Map<String, dynamic>>> streamKingdomDomains(String kingdomId) => _supabase
        .from('domains')
        .stream(primaryKey: ['id'])
        .eq('kingdom_id', kingdomId)
        .order('created_at', ascending: true)
        .map((list) {
          return (list as List<dynamic>)
              .map((item) => item as Map<String, dynamic>)
              .toList();
        });

  /// Get a single domain
  Future<Map<String, dynamic>?> getDomainById(String domainId) async {
    try {
      final response = await _supabase
          .from('domains')
          .select()
          .eq('id', domainId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error fetching domain: $e');
      return null;
    }
  }

  // ============================================================================
  // MERCENARY INVITES
  // ============================================================================

  /// Send mercenary invite
  Future<Map<String, dynamic>?> inviteMercenary({
    required String domainId,
    required String kingdomId,
    required String familyId,
    required String mercenaryEmail,
    int expirationDays = 7,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not authenticated');

      // Find mercenary by email
      final mercenaryResponse = await _supabase
          .from('profiles')
          .select('id')
          .eq('email', mercenaryEmail)
          .single();

      final mercenaryId = mercenaryResponse['id'] as String;

      // Generate invite code
      final inviteCode = _generateInviteCode();
      final expiresAt =
          DateTime.now().add(Duration(days: expirationDays)).toIso8601String();

      final response = await _supabase
          .from('mercenary_invites')
          .insert({
            'domain_id': domainId,
            'kingdom_id': kingdomId,
            'family_id': familyId,
            'mercenary_id': mercenaryId,
            'invited_by': userId,
            'code': inviteCode,
            'expires_at': expiresAt,
          })
          .select()
          .single();

      print('✅ Mercenary invited: $mercenaryEmail (Code: $inviteCode)');
      return response;
    } catch (e) {
      print('❌ Error inviting mercenary: $e');
      return null;
    }
  }

  /// Get mercenary invites
  Future<List<Map<String, dynamic>>> getMercenaryInvites() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('mercenary_invites')
          .select('''
            id,
            code,
            status,
            expires_at,
            created_at,
            domains(name, icon),
            kingdoms(name, icon),
            profiles:invited_by(display_name, email)
          ''')
          .eq('mercenary_id', userId)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching invites: $e');
      return [];
    }
  }

  /// Accept mercenary invite
  Future<bool> acceptMercenaryInvite(String inviteCode) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      // Get invite details
      final inviteResponse = await _supabase
          .from('mercenary_invites')
          .select()
          .eq('code', inviteCode)
          .eq('status', 'pending')
          .single();

      final invite = inviteResponse;
      final domainId = invite['domain_id'] as String;
      final invitedBy = invite['invited_by'] as String;

      // Check expiration
      final expiresAt = DateTime.parse(invite['expires_at'] as String);
      if (expiresAt.isBefore(DateTime.now())) {
        throw Exception('Invite expired');
      }

      // Grant mercenary access
      await _supabase.from('mercenary_access').insert({
        'domain_id': domainId,
        'mercenary_id': userId,
        'invited_by': invitedBy,
      });

      // Update invite status
      await _supabase
          .from('mercenary_invites')
          .update({
            'status': 'accepted',
            'accepted_at': DateTime.now().toIso8601String(),
          })
          .eq('code', inviteCode);

      print('✅ Mercenary invite accepted');
      return true;
    } catch (e) {
      print('❌ Error accepting invite: $e');
      return false;
    }
  }

  /// Reject mercenary invite
  Future<bool> rejectMercenaryInvite(String inviteCode) async {
    try {
      await _supabase
          .from('mercenary_invites')
          .update({'status': 'rejected'})
          .eq('code', inviteCode);

      print('✅ Mercenary invite rejected');
      return true;
    } catch (e) {
      print('❌ Error rejecting invite: $e');
      return false;
    }
  }

  // ============================================================================
  // MERCENARY ACCESS
  // ============================================================================

  /// Get domains accessible by user as mercenary
  Future<List<Map<String, dynamic>>> getMercenaryAccessibleDomains() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('mercenary_access')
          .select('''
            id,
            domain_id,
            domains(
              id,
              name,
              icon,
              region_type,
              kingdom_id,
              kingdoms(name, icon)
            )
          ''')
          .eq('mercenary_id', userId);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching accessible domains: $e');
      return [];
    }
  }

  /// Check if user has access to a domain
  Future<bool> hasDomainAccess(String domainId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      // Check if user is family member
      final profile = await _supabase
          .from('profiles')
          .select('family_id')
          .eq('id', userId)
          .single();

      final familyId = profile['family_id'] as String?;
      if (familyId == null) return false;

      // Check if domain belongs to user's family
      final domain = await _supabase
          .from('domains')
          .select('family_id')
          .eq('id', domainId)
          .single();

      if (domain['family_id'] == familyId) return true;

      // Check if user has mercenary access
      final accessResponse = await _supabase
          .from('mercenary_access')
          .select('id')
          .eq('domain_id', domainId)
          .eq('mercenary_id', userId);

      return (accessResponse as List).isNotEmpty;
    } catch (e) {
      print('❌ Error checking access: $e');
      return false;
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random =
        List.generate(8, (index) => chars[index % chars.length]).join();
    return random;
  }
}