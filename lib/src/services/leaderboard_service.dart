import 'package:supabase_flutter/supabase_flutter.dart';

class LeaderboardService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get family leaderboard
  Future<List<Map<String, dynamic>>> getFamilyLeaderboard(
    String familyId, {
    String sortBy = 'level', // 'level', 'xp', 'quests'
    int limit = 10,
  }) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('''
            id,
            display_name,
            level,
            total_xp,
            quests_completed,
            avatar_url
          ''')
          .eq('family_id', familyId)
          .order(
            sortBy == 'level'
                ? 'level'
                : sortBy == 'quests'
                    ? 'quests_completed'
                    : 'total_xp',
            ascending: false,
          )
          .limit(limit);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching leaderboard: $e');
      return [];
    }
  }

  /// Get global leaderboard (all families)
  Future<List<Map<String, dynamic>>> getGlobalLeaderboard({
    String sortBy = 'level',
    int limit = 50,
  }) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('''
            id,
            display_name,
            level,
            total_xp,
            quests_completed,
            avatar_url,
            family:families(name)
          ''')
          .order(
            sortBy == 'level'
                ? 'level'
                : sortBy == 'quests'
                    ? 'quests_completed'
                    : 'total_xp',
            ascending: false,
          )
          .limit(limit);

      return (response as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('❌ Error fetching global leaderboard: $e');
      return [];
    }
  }

  /// Get member rank in family
  Future<int> getMemberRankInFamily(String familyId, String memberId) async {
    try {
      final allMembers = await getFamilyLeaderboard(familyId, limit: 1000);
      final rank = allMembers.indexWhere((m) => m['id'] == memberId);
      return rank >= 0 ? rank + 1 : -1;
    } catch (e) {
      print('❌ Error fetching rank: $e');
      return -1;
    }
  }

  /// Get member rank globally
  Future<int> getMemberRankGlobally(String memberId) async {
    try {
      final allMembers = await getGlobalLeaderboard(limit: 10000);
      final rank = allMembers.indexWhere((m) => m['id'] == memberId);
      return rank >= 0 ? rank + 1 : -1;
    } catch (e) {
      print('❌ Error fetching global rank: $e');
      return -1;
    }
  }
}
