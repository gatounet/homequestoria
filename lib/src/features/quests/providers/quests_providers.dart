import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/quests_service.dart';

// ✅ NO WIDGET IMPORTS - that's it!

final questsServiceProvider = Provider((ref) {
  final supabase = Supabase.instance.client;
  return QuestsService(supabase);
});

final familyQuestsProvider = FutureProvider.family<List<Quest>, String>((ref, familyId) async {
  final questsService = ref.watch(questsServiceProvider);
  return questsService.getFamilyQuests(familyId);
});

final userAssignedQuestsProvider = FutureProvider<List<Quest>>((ref) async {
  final supabase = Supabase.instance.client;
  final currentUser = supabase.auth.currentUser;

  if (currentUser == null) return [];

  final questsService = ref.watch(questsServiceProvider);
  return questsService.getUserAssignedQuests(currentUser.id);
});

final createQuestProvider = StateNotifierProvider<CreateQuestNotifier, AsyncValue<Quest?>>((ref) {
  final questsService = ref.watch(questsServiceProvider);
  return CreateQuestNotifier(questsService, ref);
});

class CreateQuestNotifier extends StateNotifier<AsyncValue<Quest?>> {
  final QuestsService _questsService;
  final Ref _ref;

  CreateQuestNotifier(this._questsService, this._ref) : super(const AsyncValue.data(null));

  Future<void> createQuest({
    required String familyId,
    required String title,
    required String description,
    required int xpReward,
    String? assignedTo,
  }) async {
    state = const AsyncValue.loading();
    try {
      final quest = await _questsService.createQuest(
        familyId: familyId,
        title: title,
        description: description,
        xpReward: xpReward,
        assignedTo: assignedTo,
      );

      _ref.refresh(familyQuestsProvider(familyId));
      state = AsyncValue.data(quest);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final updateQuestStatusProvider = StateNotifierProvider<UpdateQuestStatusNotifier, AsyncValue<bool>>((ref) {
  final questsService = ref.watch(questsServiceProvider);
  return UpdateQuestStatusNotifier(questsService, ref);
});

class UpdateQuestStatusNotifier extends StateNotifier<AsyncValue<bool>> {
  final QuestsService _questsService;
  final Ref _ref;

  UpdateQuestStatusNotifier(this._questsService, this._ref) : super(const AsyncValue.data(false));

  Future<void> updateStatus(
    String questId,
    String status,
    String familyId,
    String userId,
  ) async {
    state = const AsyncValue.loading();
    try {
      await _questsService.updateQuestStatus(questId, status);
      _ref.refresh(familyQuestsProvider(familyId));
      _ref.refresh(userAssignedQuestsProvider);
      state = const AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final assignQuestProvider = StateNotifierProvider<AssignQuestNotifier, AsyncValue<bool>>((ref) {
  final questsService = ref.watch(questsServiceProvider);
  return AssignQuestNotifier(questsService, ref);
});

class AssignQuestNotifier extends StateNotifier<AsyncValue<bool>> {
  final QuestsService _questsService;
  final Ref _ref;

  AssignQuestNotifier(this._questsService, this._ref) : super(const AsyncValue.data(false));

  Future<void> assignQuest(String questId, String userId, String familyId) async {
    state = const AsyncValue.loading();
    try {
      await _questsService.assignQuest(questId, userId);
      _ref.refresh(familyQuestsProvider(familyId));
      _ref.refresh(userAssignedQuestsProvider);
      state = const AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}