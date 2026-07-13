import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/kingdom_service.dart';

// ============================================================================
// KINGDOM STREAM PROVIDER
// ============================================================================

final kingdomStreamProvider =
    StreamProvider<Map<String, dynamic>?>((ref) async* {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) {
    yield null;
    return;
  }

  try {
    // Get family_id from profiles
    final profileResponse = await Supabase.instance.client
        .from('profiles')
        .select('family_id')
        .eq('id', userId)
        .single();

    final familyId = profileResponse['family_id'] as String?;
    if (familyId == null) {
      yield null;
      return;
    }

    // Stream kingdoms for this family
    yield* Supabase.instance.client
        .from('kingdoms')
        .stream(primaryKey: ['id'])
        .map((list) {
          if (list.isEmpty) return null;
          final kingdoms = list
              .where((item) => item['family_id'] == familyId)
              .toList();
          return kingdoms.isNotEmpty ? kingdoms.first : null;
        });
  } catch (e) {
    print('❌ Error in kingdomStreamProvider: $e');
    yield null;
  }
});

// ============================================================================
// DOMAINS STREAM PROVIDER
// ============================================================================

final domainsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) async* {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) {
    yield [];
    return;
  }

  try {
    // Get family_id from profiles
    final profileResponse = await Supabase.instance.client
        .from('profiles')
        .select('family_id')
        .eq('id', userId)
        .single();

    final familyId = profileResponse['family_id'] as String?;
    if (familyId == null) {
      yield [];
      return;
    }

    // Stream domains for this family
    yield* Supabase.instance.client
        .from('domains')
        .stream(primaryKey: ['id'])
        .map((list) => list
              .where((item) => item['family_id'] == familyId)
              .toList());
  } catch (e) {
    print('❌ Error in domainsStreamProvider: $e');
    yield [];
  }
});

// ============================================================================
// CREATE KINGDOM PROVIDER
// ============================================================================

final createKingdomProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final name = params['name'] as String;
  final icon = params['icon'] as String;
  final description = params['description'] as String? ?? '';

  try {
    print('🔵 Creating kingdom: $name');

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Get family_id
    final profileResponse = await Supabase.instance.client
        .from('profiles')
        .select('family_id')
        .eq('id', userId)
        .single();

    final familyId = profileResponse['family_id'] as String?;
    if (familyId == null) {
      throw Exception('User does not belong to a family');
    }

    // Generate invitation code
    final code = 'KGD${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // Create kingdom - WITHOUT created_by
    await Supabase.instance.client.from('kingdoms').insert({
      'name': name,
      'icon': icon,
      'description': description,
      'family_id': familyId,
      'code': code,
    });

    print('✅ Kingdom created successfully: $name');
  } catch (e) {
    print('❌ Error creating kingdom: $e');
    rethrow;
  }
});

// ============================================================================
// CREATE DOMAIN PROVIDER
// ============================================================================

final createDomainProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final name = params['name'] as String;
  final icon = params['icon'] as String;
  final description = params['description'] as String? ?? '';
  final regionType = params['regionType'] as String;
  final levelRequirement = params['levelRequirement'] as int? ?? 1;
  final mercenaryAccess = params['mercenaryAccess'] as bool? ?? true;

  try {
    print('🔵 Creating domain: $name');

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Get family_id and kingdom_id
    final profileResponse = await Supabase.instance.client
        .from('profiles')
        .select('family_id')
        .eq('id', userId)
        .single();

    final familyId = profileResponse['family_id'] as String?;
    if (familyId == null) {
      throw Exception('User does not belong to a family');
    }

    // Get kingdom for this family
    final kingdomResponse = await Supabase.instance.client
        .from('kingdoms')
        .select('id')
        .eq('family_id', familyId)
        .single();

    final kingdomId = kingdomResponse['id'] as String;

    // Create domain - WITHOUT created_by
    await Supabase.instance.client.from('domains').insert({
      'name': name,
      'icon': icon,
      'description': description,
      'region_type': regionType,
      'kingdom_id': kingdomId,
      'family_id': familyId,
      'level_requirement': levelRequirement,
      'mercenary_access': mercenaryAccess,
    });

    print('✅ Domain created successfully: $name');
  } catch (e) {
    print('❌ Error creating domain: $e');
    rethrow;
  }
});

// ============================================================================
// FAMILY ID PROVIDER
// ============================================================================

final familyIdProvider = FutureProvider<String?>((ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return null;

  try {
    final response = await Supabase.instance.client
        .from('profiles')
        .select('family_id')
        .eq('id', userId)
        .single();

    return response['family_id'] as String?;
  } catch (e) {
    return null;
  }
});