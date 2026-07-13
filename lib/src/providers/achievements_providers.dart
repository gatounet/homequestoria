import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/achievements_service.dart';

final achievementsServiceProvider = Provider((ref) {
  return AchievementsService(); // No parameters!
});

final userAchievementsProvider = FutureProvider.family<List<dynamic>, String>((ref, userId) async {
  try {
    final data = await Supabase.instance.client
        .from('achievements')
        .select()
        .eq('user_id', userId);
    return data ?? [];
  } catch (e) {
    return [];
  }
});
