import 'package:supabase_flutter/supabase_flutter.dart';

class AchievementsService {
  final SupabaseClient? _supabaseClient;

  AchievementsService({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient;

  late List<Map<String, dynamic>> achievements = [];

  Future<void> initialize() async {
    try {
      final response = await Supabase.instance.client
          .from('achievements')
          .select();
      achievements = List<Map<String, dynamic>>.from(response ?? []);
    } catch (e) {
      print('Error initializing achievements: $e');
    }
  }

  Future<void> unlockAchievement(String memberId, String achievementId) async {
    try {
      await Supabase.instance.client.from('member_achievements').insert({
        'member_id': memberId,
        'achievement_id': achievementId,
        'unlocked_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error unlocking achievement: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMemberAchievements(
      String memberId) async {
    try {
      final response = await Supabase.instance.client
          .from('member_achievements')
          .select()
          .eq('member_id', memberId);

      return List<Map<String, dynamic>>.from(response ?? []);
    } catch (e) {
      print('Error getting member achievements: $e');
      return [];
    }
  }

  Future<void> updateMemberXP(String memberId, int xpReward) async {
    try {
      // Get current XP
      final response = await Supabase.instance.client
          .from('profiles')
          .select('total_xp')
          .eq('id', memberId)
          .single();

      final currentXp = (response['total_xp'] as int?) ?? 0;
      final newXp = currentXp + xpReward;

      // Update with new XP
      await Supabase.instance.client
          .from('profiles')
          .update({'total_xp': newXp}).eq('id', memberId);
    } catch (e) {
      print('Error updating member XP: $e');
    }
  }

  List<Map<String, dynamic>> getAllAchievements() => achievements;

  Future<Map<String, dynamic>> getMemberProgress(String memberId) async {
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', memberId)
          .single();

      final unlocked = await Supabase.instance.client
          .from('member_achievements')
          .select()
          .eq('member_id', memberId);

      return {
        'total_xp': (profile['total_xp'] as int?) ?? 0,
        'total_achievements': achievements.length,
        'unlocked_achievements': (unlocked as List).length,
        'progress_percent': achievements.isEmpty
            ? 0
            : (((unlocked as List).length / achievements.length) * 100)
                .toInt(),
      };
    } catch (e) {
      print('Error getting member progress: $e');
      return {
        'total_xp': 0,
        'total_achievements': 0,
        'unlocked_achievements': 0,
        'progress_percent': 0,
      };
    }
  }
}
