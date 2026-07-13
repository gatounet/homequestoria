import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/family_service.dart';

final familyServiceProvider = Provider((ref) {
  final supabase = Supabase.instance.client;
  return FamilyService(supabase);
});

final familyMembersProvider = FutureProvider.family<List<FamilyMember>, String>((ref, familyId) async {
  final familyService = ref.watch(familyServiceProvider);
  return familyService.getFamilyMembers(familyId);
});

final familyDataProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, familyId) async {
  final familyService = ref.watch(familyServiceProvider);
  try {
    return await familyService.getFamilyData(familyId);
  } catch (e) {
    return null;
  }
});

final familyDomainsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, familyId) async {
  final familyService = ref.watch(familyServiceProvider);
  return familyService.getFamilyDomains(familyId);
});

final createDomainProvider = StateNotifierProvider<CreateDomainNotifier, AsyncValue<Map<String, dynamic>?>>((ref) {
  final familyService = ref.watch(familyServiceProvider);
  return CreateDomainNotifier(familyService, ref);
});

class CreateDomainNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>?>> {

  CreateDomainNotifier(this._familyService, this._ref) : super(const AsyncValue.data(null));
  final FamilyService _familyService;
  final Ref _ref;

  Future<void> createDomain({
    required String familyId,
    required String name,
    required String icon,
    String? description,
    String? color,
  }) async {
    state = const AsyncValue.loading();
    try {
      final domain = await _familyService.createDomain(
        familyId: familyId,
        name: name,
        icon: icon,
        description: description,
        color: color,
      );

      _ref.refresh(familyDomainsProvider(familyId));
      state = AsyncValue.data(domain);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final updateDomainProvider = StateNotifierProvider<UpdateDomainNotifier, AsyncValue<bool>>((ref) {
  final familyService = ref.watch(familyServiceProvider);
  return UpdateDomainNotifier(familyService, ref);
});

class UpdateDomainNotifier extends StateNotifier<AsyncValue<bool>> {

  UpdateDomainNotifier(this._familyService, this._ref) : super(const AsyncValue.data(false));
  final FamilyService _familyService;
  final Ref _ref;

  Future<void> updateDomain({
    required String domainId,
    required String familyId,
    required String name,
    required String icon,
    String? description,
    String? color,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _familyService.updateDomain(
        domainId: domainId,
        name: name,
        icon: icon,
        description: description,
        color: color,
      );

      _ref.refresh(familyDomainsProvider(familyId));
      state = const AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final deleteDomainProvider = StateNotifierProvider<DeleteDomainNotifier, AsyncValue<bool>>((ref) {
  final familyService = ref.watch(familyServiceProvider);
  return DeleteDomainNotifier(familyService, ref);
});

class DeleteDomainNotifier extends StateNotifier<AsyncValue<bool>> {

  DeleteDomainNotifier(this._familyService, this._ref) : super(const AsyncValue.data(false));
  final FamilyService _familyService;
  final Ref _ref;

  Future<void> deleteDomain(String domainId, String familyId) async {
    state = const AsyncValue.loading();
    try {
      await _familyService.deleteDomain(domainId);
      _ref.refresh(familyDomainsProvider(familyId));
      state = const AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
