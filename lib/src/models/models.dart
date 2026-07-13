// lib/src/models/models.dart
// Simple model definitions (without Freezed for now)

// ============================================================================
// ENUMS
// ============================================================================

enum CompletionStatus { pending, approved, rejected }
enum FamilyRole { guardian, adventurer, child, mercenary }
enum BossDamageType { quest, ability, special }

// ============================================================================
// MODELS
// ============================================================================

class QuestCompletion {

  QuestCompletion({
    required this.id,
    required this.questId,
    required this.completedById,
    required this.status,
    this.photoUrl,
    this.note,
    required this.completedAt,
    this.approvedAt,
    this.approvalNote,
  });
  final String id;
  final String questId;
  final String completedById;
  final CompletionStatus status;
  final String? photoUrl;
  final String? note;
  final DateTime completedAt;
  final DateTime? approvedAt;
  final String? approvalNote;
}

class QuestCompletionRequest {

  QuestCompletionRequest({
    required this.questId,
    required this.memberId,
    this.note,
    this.photoBytes,
  });
  final String questId;
  final String memberId;
  final String? note;
  final List<int>? photoBytes;
}

class Skill {

  Skill({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.maxLevel,
  });
  final String id;
  final String name;
  final String description;
  final String icon;
  final int maxLevel;
}

class MemberSkill {

  MemberSkill({
    required this.id,
    required this.memberId,
    required this.skillId,
    required this.level,
    required this.xp,
    required this.xpNeeded,
  });
  final String id;
  final String memberId;
  final String skillId;
  final int level;
  final int xp;
  final int xpNeeded;

  double get progressPercent => xp / xpNeeded;
  bool get canLevelUp => xp >= xpNeeded;
}

class Boss {

  Boss({
    required this.id,
    required this.familyId,
    required this.name,
    required this.maxHp,
    required this.currentHp,
    this.imageUrl,
    required this.defeatedAt,
    required this.isActive,
  });
  final String id;
  final String familyId;
  final String name;
  final int maxHp;
  final int currentHp;
  final String? imageUrl;
  final DateTime defeatedAt;
  final bool isActive;

  double get healthPercent => currentHp / maxHp;
  bool get isNearDeath => healthPercent < 0.25;
}

class RewardResult {

  RewardResult({
    required this.xpAwarded,
    required this.goldAwarded,
    required this.skillXpAwarded,
    required this.bossDamageDealt,
    required this.isLevelUp,
    this.newLevel,
  });
  final int xpAwarded;
  final int goldAwarded;
  final Map<String, int> skillXpAwarded;
  final int bossDamageDealt;
  final bool isLevelUp;
  final int? newLevel;
}

class MemberProgression {

  MemberProgression({
    required this.memberId,
    required this.level,
    required this.totalXp,
    required this.xpToNextLevel,
    required this.gold,
    required this.questsCompleted,
    required this.totalSkillXp,
  });
  final String memberId;
  final int level;
  final int totalXp;
  final int xpToNextLevel;
  final int gold;
  final int questsCompleted;
  final int totalSkillXp;

  double get levelProgress => totalXp / xpToNextLevel;
}

class FamilyInvitation {

  FamilyInvitation({
    required this.id,
    required this.familyId,
    required this.invitedEmail,
    required this.role,
    required this.status,
    required this.expiresAt,
    this.acceptedBy,
    required this.createdAt,
  });
  final String id;
  final String familyId;
  final String invitedEmail;
  final FamilyRole role;
  final String status;
  final DateTime expiresAt;
  final String? acceptedBy;
  final DateTime createdAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isStillValid => !isExpired && status == 'pending';
}

class QuestWithSkills {

  QuestWithSkills({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.goldReward,
    required this.skillIds,
    required this.skillXpRewards,
  });
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final int goldReward;
  final List<String> skillIds;
  final List<int> skillXpRewards;
}

class QuestApprovalNotification {

  QuestApprovalNotification({
    required this.completionId,
    required this.questTitle,
    required this.memberName,
    required this.xpEarned,
    required this.goldEarned,
  });
  final String completionId;
  final String questTitle;
  final String memberName;
  final int xpEarned;
  final int goldEarned;
}

class Chronicle {

  Chronicle({
    required this.id,
    required this.familyId,
    required this.type,
    required this.title,
    this.description,
    required this.createdAt,
    this.metadata,
  });
  final String id;
  final String familyId;
  final String type;
  final String title;
  final String? description;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;
}
