import 'package:supabase_flutter/supabase_flutter.dart';

class FamilyService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ============================================================================
  // CREATE FAMILY
  // ============================================================================

  /// Create a new family
  Future<Map<String, dynamic>?> createFamily({
    required String familyName,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Generate unique family code
      final familyCode = _generateFamilyCode();

      final response = await _supabase
          .from('families')
          .insert({
            'name': familyName,
            'code': familyCode,
            'created_by': userId,
          })
          .select()
          .single();

      print('✅ Family created: $familyName (Code: $familyCode)');
      return response;
    } catch (e) {
      print('❌ Error creating family: $e');
      return null;
    }
  }

  // ============================================================================
  // JOIN FAMILY
  // ============================================================================

  /// Join a family by code
  Future<Map<String, dynamic>?> joinFamilyByCode(String familyCode) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Find family by code
      final familyResponse = await _supabase
          .from('families')
          .select()
          .eq('code', familyCode.toUpperCase())
          .single();

      final family = familyResponse;
      final familyId = family['id'] as String;

      // Update user profile with family_id
      await _supabase
          .from('profiles')
          .update({'family_id': familyId})
          .eq('id', userId);

      print('✅ Joined family: ${family['name']} (Code: $familyCode)');
      return family;
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('❌ Family code not found');
        throw Exception('Invalid family code');
      }
      throw Exception('Error joining family: ${e.message}');
    } catch (e) {
      print('❌ Error joining family: $e');
      return null;
    }
  }

  // ============================================================================
  // GET FAMILY
  // ============================================================================

  /// Get current user's family
  Future<Map<String, dynamic>?> getCurrentUserFamily() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final profile = await _supabase
          .from('profiles')
          .select('family_id')
          .eq('id', userId)
          .single();

      final familyId = profile['family_id'] as String?;
      if (familyId == null) return null;

      final family = await _supabase
          .from('families')
          .select()
          .eq('id', familyId)
          .single();

      return family;
    } catch (e) {
      print('❌ Error fetching family: $e');
      return null;
    }
  }

  /// Get family by ID
  Future<Map<String, dynamic>?> getFamilyById(String familyId) async {
    try {
      final response = await _supabase
          .from('families')
          .select()
          .eq('id', familyId)
          .single();

      return response;
    } catch (e) {
      print('❌ Error fetching family: $e');
      return null;
    }
  }

  // ============================================================================
  // GET FAMILY MEMBERS
  // ============================================================================

  /// Get all members of a family
  Future<List<Map<String, dynamic>>> getFamilyMembers(String familyId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('''
            id,
            email,
            display_name,
            avatar_url,
            level,
            total_xp
          ''')
          .eq('family_id', familyId)
          .order('display_name', ascending: true);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching family members: $e');
      return [];
    }
  }

  /// Stream family members in real-time
  Stream<List<Map<String, dynamic>>> streamFamilyMembers(String familyId) => _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .order('display_name', ascending: true)
        .map((list) {
          return (list as List<dynamic>)
              .map((item) => item as Map<String, dynamic>)
              .toList();
        });

  // ============================================================================
  // LEAVE FAMILY
  // ============================================================================

  /// Leave current family
  Future<bool> leaveFamily() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase
          .from('profiles')
          .update({'family_id': null})
          .eq('id', userId);

      print('✅ Left family');
      return true;
    } catch (e) {
      print('❌ Error leaving family: $e');
      return false;
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Generate a unique family code (6 uppercase letters + numbers)
  String _generateFamilyCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = List.generate(6, (index) => chars[(index * 7) % chars.length]).join();
    return random;
  }

  /// Check if family code exists
  Future<bool> familyCodeExists(String familyCode) async {
    try {
      final response = await _supabase
          .from('families')
          .select('id')
          .eq('code', familyCode.toUpperCase())
          .single();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}