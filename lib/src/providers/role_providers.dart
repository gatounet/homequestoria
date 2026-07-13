import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/role_service.dart';
import '../services/quest_assignment_service.dart';

// ============================================================================
// USER ROLE PROVIDER
// ============================================================================

final userRoleProvider =
    FutureProvider.family<String?, String>((ref, familyId) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return null;

  final service = RoleService();
  return service.getUserRole(familyId, userId);
});

// ============================================================================
// FAMILY MEMBERS PROVIDER
// ============================================================================

final familyMembersProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, familyId) async {
  final service = RoleService();
  return service.getFamilyMembers(familyId);
});

// ============================================================================
// IS GARDIEN PROVIDER
// ============================================================================

final isGardienProvider =
    FutureProvider.family<bool, String>((ref, familyId) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return false;

  final service = RoleService();
  return service.isGardien(familyId, userId);
});

// ============================================================================
// USER ASSIGNED QUESTS PROVIDER
// ============================================================================

final userAssignedQuestsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];

  final service = QuestAssignmentService();
  return service.getUserAssignedQuests(userId);
});

// ============================================================================
// QUEST ASSIGNMENTS PROVIDER
// ============================================================================

final questAssignmentsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, questId) async {
  final service = QuestAssignmentService();
  return service.getQuestAssignments(questId);
});

// ============================================================================
// INVITE AVENTURIER PROVIDER
// ============================================================================

final inviteAventurierProvider =
    FutureProvider.family<String, Map<String, dynamic>>((ref, params) async {
  final familyId = params['familyId'] as String;
  final email = params['email'] as String?;

  final service = RoleService();
  final code = await service.inviteAventurier(familyId, email);
  
  // Invalidate family members after invitation
  ref.invalidate(familyMembersProvider(familyId));
  
  return code;
});

// ============================================================================
// ACCEPT INVITATION PROVIDER
// ============================================================================

final acceptInvitationProvider =
    FutureProvider.family<void, String>((ref, invitationCode) async {
  final service = RoleService();
  await service.acceptInvitation(invitationCode);
});

// ============================================================================
// ASSIGN QUEST PROVIDER
// ============================================================================

final assignQuestProvider =
    FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final questId = params['questId'] as String;
  final userId = params['userId'] as String;

  final service = QuestAssignmentService();
  await service.assignQuestToAventurier(questId, userId);
  
  // Invalidate quest assignments
  ref.invalidate(questAssignmentsProvider(questId));
});

// ============================================================================
// UPDATE QUEST STATUS PROVIDER
// ============================================================================

final updateQuestStatusProvider =
    FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final assignmentId = params['assignmentId'] as String;
  final status = params['status'] as String;

  final service = QuestAssignmentService();
  await service.updateQuestStatus(assignmentId, status);
});
