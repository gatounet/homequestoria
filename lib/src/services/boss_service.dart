import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class BossService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get current boss for family
  Future<Boss?> getBoss(String familyId) async {
    try {
      final response = await _supabase
          .from('bosses')
          .select()
          .eq('family_id', familyId)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) return null;

      return Boss(
        id: response['id'] as String,
        familyId: familyId,
        name: response['name'] as String,
        maxHp: response['max_hp'] as int,
        currentHp: response['current_hp'] as int,
        imageUrl: response['icon'] as String?,
        defeatedAt: response['defeated_at'] != null
            ? DateTime.parse(response['defeated_at'] as String)
            : DateTime.now().add(const Duration(days: 30)),
        isActive: response['is_active'] as bool,
      );
    } catch (e) {
      print('❌ Error fetching boss: $e');
      return null;
    }
  }

  /// Deal damage to boss
  Future<int> dealDamage({
    required String bossId,
    required String memberId,
    required String familyId,
    required int damage,
  }) async {
    try {
      // Record damage
      await _supabase.from('boss_damage').insert({
        'boss_id': bossId,
        'member_id': memberId,
        'family_id': familyId,
        'damage_amount': damage,
      });

      // Get current boss HP
      final bossResponse = await _supabase
          .from('bosses')
          .select()
          .eq('id', bossId)
          .single();

      int currentHp = bossResponse['current_hp'] as int;
      final maxHp = bossResponse['max_hp'] as int;

      // Reduce HP
      currentHp = (currentHp - damage).clamp(0, maxHp);

      // Update boss HP
      await _supabase
          .from('bosses')
          .update({
            'current_hp': currentHp,
            if (currentHp <= 0) 'is_active': false,
            if (currentHp <= 0) 'defeated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', bossId);

      return currentHp;
    } catch (e) {
      print('❌ Error dealing damage: $e');
      return -1;
    }
  }

  /// Get total family damage to current boss
  Future<int> getTotalFamilyDamage(String bossId, String familyId) async {
    try {
      final response = await _supabase
          .from('boss_damage')
          .select('damage_amount')
          .eq('boss_id', bossId)
          .eq('family_id', familyId);

      int total = 0;
      for (var item in response as List<dynamic>) {
        total += item['damage_amount'] as int;
      }

      return total;
    } catch (e) {
      print('❌ Error fetching total damage: $e');
      return 0;
    }
  }

  /// Get boss history
  Future<List<dynamic>> getBossHistory(String familyId) async {
    try {
      final response = await _supabase
          .from('bosses')
          .select()
          .eq('family_id', familyId)
          .eq('is_active', false)
          .order('defeated_at', ascending: false)
          .limit(10);

      return response as List<dynamic>;
    } catch (e) {
      print('❌ Error fetching boss history: $e');
      return [];
    }
  }

  /// Create new boss
  Future<bool> createBoss({
    required String familyId,
    required String name,
    required String description,
    required int maxHp,
  }) async {
    try {
      await _supabase.from('bosses').insert({
        'family_id': familyId,
        'name': name,
        'description': description,
        'max_hp': maxHp,
        'current_hp': maxHp,
        'is_active': true,
      });

      return true;
    } catch (e) {
      print('❌ Error creating boss: $e');
      return false;
    }
  }

  /// Stream boss (real-time updates)
  Stream<Boss?> streamBoss(String familyId) {
    return _supabase
        .from('bosses')
        .stream(primaryKey: ['id'])
        .eq('family_id', familyId)
        .eq('is_active', true)
        .map((list) {
          if (list.isEmpty) return null;
          final data = list.first as Map<String, dynamic>;
          return Boss(
            id: data['id'] as String,
            familyId: familyId,
            name: data['name'] as String,
            maxHp: data['max_hp'] as int,
            currentHp: data['current_hp'] as int,
            imageUrl: data['icon'] as String?,
            defeatedAt: data['defeated_at'] != null
                ? DateTime.parse(data['defeated_at'] as String)
                : DateTime.now().add(const Duration(days: 30)),
            isActive: data['is_active'] as bool,
          );
        });
  }
}
