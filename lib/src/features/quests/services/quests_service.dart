import 'package:supabase_flutter/supabase_flutter.dart';

class Quest {

  Quest({
    required this.id,
    required this.familyId,
    required this.title,
    required this.description,
    required this.xpReward,
    this.assignedTo,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  factory Quest.fromJson(Map<String, dynamic> json) {
    return Quest(
      id: json['id'],
      familyId: json['family_id'],
      title: json['title'],
      description: json['description'],
      xpReward: json['xp_reward'],
      assignedTo: json['assigned_to'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
    );
  }
  final String id;
  final String familyId;
  final String title;
  final String description;
  final int xpReward;
  final String? assignedTo;
  final String status; // 'pending', 'in_progress', 'completed'
  final DateTime createdAt;
  final DateTime? completedAt;

  Map<String, dynamic> toJson() => {
      'id': id,
      'family_id': familyId,
      'title': title,
      'description': description,
      'xp_reward': xpReward,
      'assigned_to': assignedTo,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
}

class QuestsService {

  QuestsService(this._supabase);
  final SupabaseClient _supabase;

  // Create a new quest
  Future<Quest> createQuest({
    required String familyId,
    required String title,
    required String description,
    required int xpReward,
    String? assignedTo,
  }) async {
    final response = await _supabase
        .from('quests')
        .insert({
          'family_id': familyId,
          'title': title,
          'description': description,
          'xp_reward': xpReward,
          'assigned_to': assignedTo,
          'status': 'pending',
          'created_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();

    return Quest.fromJson(response);
  }

  // Get family quests
  Future<List<Quest>> getFamilyQuests(String familyId) async {
    final response = await _supabase
        .from('quests')
        .select()
        .eq('family_id', familyId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Quest.fromJson(json))
        .toList();
  }

  // Get quests assigned to user
  Future<List<Quest>> getUserAssignedQuests(String userId) async {
    final response = await _supabase
        .from('quests')
        .select()
        .eq('assigned_to', userId)
        .neq('status', 'completed')
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Quest.fromJson(json))
        .toList();
  }

  // Update quest status
  Future<Quest> updateQuestStatus(String questId, String status) async {
    final completedAt = status == 'completed' ? DateTime.now().toIso8601String() : null;

    final response = await _supabase
        .from('quests')
        .update({
          'status': status,
          if (completedAt != null) 'completed_at': completedAt,
        })
        .eq('id', questId)
        .select()
        .single();

    return Quest.fromJson(response);
  }

  // Assign quest to user
  Future<Quest> assignQuest(String questId, String userId) async {
    final response = await _supabase
        .from('quests')
        .update({'assigned_to': userId, 'status': 'in_progress'})
        .eq('id', questId)
        .select()
        .single();

    return Quest.fromJson(response);
  }

  // Delete quest
  Future<void> deleteQuest(String questId) async {
    await _supabase.from('quests').delete().eq('id', questId);
  }
}
