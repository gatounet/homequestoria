import 'package:supabase_flutter/supabase_flutter.dart';

class FamilyMember {

  FamilyMember({
    required this.userId,
    required this.username,
    required this.role,
    required this.level,
    required this.totalXp,
    required this.questsCompleted,
    required this.joinedAt,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      userId: json['user_id'],
      username: json['username'],
      role: json['role'],
      level: json['level'] ?? 1,
      totalXp: json['total_xp'] ?? 0,
      questsCompleted: json['quests_completed'] ?? 0,
      joinedAt: DateTime.parse(json['joined_at']),
    );
  }
  final String userId;
  final String username;
  final String role;
  final int level;
  final int totalXp;
  final int questsCompleted;
  final DateTime joinedAt;
}

class FamilyService {

  FamilyService(this._supabase);
  final SupabaseClient _supabase;

  // Get all family members
  Future<List<FamilyMember>> getFamilyMembers(String familyId) async {
    final response = await _supabase
        .from('family_members')
        .select('''
          user_id,
          username,
          role,
          level,
          total_xp,
          quests_completed,
          joined_at
        ''')
        .eq('family_id', familyId)
        .order('joined_at', ascending: false);

    return (response as List)
        .map((json) => FamilyMember.fromJson(json))
        .toList();
  }

  // Invite a member via email
  Future<void> inviteMember({
    required String familyId,
    required String email,
  }) async {
    // First, check if user exists
    final userResponse = await _supabase
        .from('auth.users')
        .select('id')
        .eq('email', email)
        .maybeSingle();

    if (userResponse == null) {
      throw Exception(
          'Utilisateur non trouvé. Assurez-vous qu\'ils ont un compte Homequestoria.');
    }

    final userId = userResponse['id'];

    // Check if already a member
    final existingMember = await _supabase
        .from('family_members')
        .select()
        .eq('family_id', familyId)
        .eq('user_id', userId)
        .maybeSingle();

    if (existingMember != null) {
      throw Exception('Cet utilisateur est déjà membre de la famille.');
    }

    // Add to family
    await _supabase.from('family_members').insert({
      'family_id': familyId,
      'user_id': userId,
      'role': 'aventurier',
      'joined_at': DateTime.now().toIso8601String(),
    });
  }

  // Remove member from family
  Future<void> removeMember({
    required String familyId,
    required String userId,
  }) async {
    await _supabase
        .from('family_members')
        .delete()
        .eq('family_id', familyId)
        .eq('user_id', userId);
  }

  // Update member role
  Future<void> updateMemberRole({
    required String familyId,
    required String userId,
    required String role,
  }) async {
    if (!['gardien', 'aventurier'].contains(role)) {
      throw Exception('Rôle invalide');
    }

    await _supabase
        .from('family_members')
        .update({'role': role})
        .eq('family_id', familyId)
        .eq('user_id', userId);
  }

  // Get family data with stats
  Future<Map<String, dynamic>> getFamilyData(String familyId) async {
    final familyResponse = await _supabase
        .from('families')
        .select()
        .eq('id', familyId)
        .single();

    final members = await getFamilyMembers(familyId);

    return {
      ...familyResponse,
      'members': members,
      'member_count': members.length,
    };
  }

  // Create domain
  Future<Map<String, dynamic>> createDomain({
    required String familyId,
    required String name,
    required String icon,
    String? description,
    String? color,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Non authentifié');

    final response = await _supabase
        .from('domains')
        .insert({
          'family_id': familyId,
          'name': name,
          'icon': icon,
          'description': description,
          'color': color ?? '#3B82F6',
          'created_by': userId,
        })
        .select()
        .single();

    return response;
  }

  // Get family domains
  Future<List<Map<String, dynamic>>> getFamilyDomains(String familyId) async => await _supabase
        .from('domains')
        .select()
        .eq('family_id', familyId)
        .order('created_at', ascending: true);

  // Update domain
  Future<Map<String, dynamic>> updateDomain({
    required String domainId,
    required String name,
    required String icon,
    String? description,
    String? color,
  }) async => await _supabase
        .from('domains')
        .update({
          'name': name,
          'icon': icon,
          'description': description,
          'color': color,
        })
        .eq('id', domainId)
        .select()
        .single();

  // Delete domain
  Future<void> deleteDomain(String domainId) async {
    await _supabase.from('domains').delete().eq('id', domainId);
  }
}
