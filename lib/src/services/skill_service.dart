import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SkillService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get all available skills
  Future<List<Skill>> getAllSkills() async {
    try {
      final response = await _supabase
          .from('skills')
          .select()
          .order('name', ascending: true);

      return (response as List<dynamic>)
          .map((item) {
            final data = item as Map<String, dynamic>;
            return Skill(
              id: data['id'] as String,
              name: data['name'] as String,
              description: data['description'] as String? ?? '',
              icon: data['icon'] as String? ?? '🎯',
              maxLevel: data['max_level'] as int? ?? 10,
            );
          })
          .toList();
    } catch (e) {
      print('❌ Error fetching skills: $e');
      return [];
    }
  }

  /// Get member skills with progression
  Future<List<MemberSkill>> getMemberSkills(String memberId) async {
    try {
      final response = await _supabase
          .from('member_skills')
          .select()
          .eq('member_id', memberId)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) {
            final data = item as Map<String, dynamic>;
            return MemberSkill(
              id: data['id'] as String,
              memberId: memberId,
              skillId: data['skill_id'] as String,
              level: data['level'] as int,
              xp: data['xp'] as int,
              xpNeeded: data['xp_needed'] as int,
            );
          })
          .toList();
    } catch (e) {
      print('❌ Error fetching member skills: $e');
      return [];
    }
  }

  /// Add XP to skill
  Future<bool> addSkillXp({
    required String memberId,
    required String skillId,
    required int xp,
  }) async {
    try {
      // Get or create member skill
      final existing = await _supabase
          .from('member_skills')
          .select()
          .eq('member_id', memberId)
          .eq('skill_id', skillId)
          .maybeSingle();

      if (existing == null) {
        // Create new
        await _supabase.from('member_skills').insert({
          'member_id': memberId,
          'skill_id': skillId,
          'level': 1,
          'xp': xp,
          'xp_needed': 100,
        });
      } else {
        // Update existing
        int newXp = (existing['xp'] as int) + xp;
        int level = existing['level'] as int;
        int xpNeeded = existing['xp_needed'] as int;

        // Check level up
        while (newXp >= xpNeeded) {
          newXp -= xpNeeded;
          level += 1;
          xpNeeded = (xpNeeded * 1.1).toInt(); // Increase required XP per level
        }

        await _supabase
            .from('member_skills')
            .update({
              'xp': newXp,
              'level': level,
              'xp_needed': xpNeeded,
            })
            .eq('id', existing['id']);
      }

      return true;
    } catch (e) {
      print('❌ Error adding skill XP: $e');
      return false;
    }
  }

  /// Get skill progress for member
  Future<MemberSkill?> getSkillProgress({
    required String memberId,
    required String skillId,
  }) async {
    try {
      final response = await _supabase
          .from('member_skills')
          .select()
          .eq('member_id', memberId)
          .eq('skill_id', skillId)
          .maybeSingle();

      if (response == null) return null;

      return MemberSkill(
        id: response['id'] as String,
        memberId: memberId,
        skillId: skillId,
        level: response['level'] as int,
        xp: response['xp'] as int,
        xpNeeded: response['xp_needed'] as int,
      );
    } catch (e) {
      print('❌ Error fetching skill progress: $e');
      return null;
    }
  }

  /// Stream member skills (real-time)
  Stream<List<MemberSkill>> streamMemberSkills(String memberId) {
    return _supabase
        .from('member_skills')
        .stream(primaryKey: ['id'])
        .eq('member_id', memberId)
        .map((list) {
          return (list as List<dynamic>)
              .map((item) {
                final data = item as Map<String, dynamic>;
                return MemberSkill(
                  id: data['id'] as String,
                  memberId: memberId,
                  skillId: data['skill_id'] as String,
                  level: data['level'] as int,
                  xp: data['xp'] as int,
                  xpNeeded: data['xp_needed'] as int,
                );
              })
              .toList();
        });
  }
}
