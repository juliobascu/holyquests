/// Fila de quest en SQLite.
class QuestRow {
  const QuestRow({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.coinReward,
    required this.icon,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int xpReward;
  final int coinReward;
  final String icon;
  final DateTime createdAt;

  factory QuestRow.fromMap(Map<String, Object?> map) => QuestRow(
        id: map['id']! as String,
        title: map['title']! as String,
        description: map['description']! as String,
        category: map['category']! as String,
        xpReward: map['xp_reward']! as int,
        coinReward: map['coin_reward']! as int,
        icon: map['icon']! as String,
        createdAt: DateTime.parse(map['created_at']! as String),
      );

  Map<String, Object?> toInsertMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'xp_reward': xpReward,
        'coin_reward': coinReward,
        'icon': icon,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Fila de asignación quest-hijo.
class QuestAssignmentRow {
  const QuestAssignmentRow({
    required this.id,
    required this.questId,
    required this.childProfileId,
    required this.status,
    required this.reviewComment,
    required this.assignedAt,
    required this.updatedAt,
    this.recurringQuestId,
    this.scheduledDate,
  });

  final String id;
  final String questId;
  final String childProfileId;
  final String status;
  final String? reviewComment;
  final DateTime assignedAt;
  final DateTime updatedAt;
  final String? recurringQuestId;
  final String? scheduledDate;

  factory QuestAssignmentRow.fromMap(Map<String, Object?> map) =>
      QuestAssignmentRow(
        id: map['id']! as String,
        questId: map['quest_id']! as String,
        childProfileId: map['child_profile_id']! as String,
        status: map['status']! as String,
        reviewComment: map['review_comment'] as String?,
        assignedAt: DateTime.parse(map['assigned_at']! as String),
        updatedAt: DateTime.parse(map['updated_at']! as String),
        recurringQuestId: map['recurring_quest_id'] as String?,
        scheduledDate: map['scheduled_date'] as String?,
      );

  Map<String, Object?> toInsertMap() => {
        'id': id,
        'quest_id': questId,
        'child_profile_id': childProfileId,
        'status': status,
        'review_comment': reviewComment,
        'assigned_at': assignedAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'recurring_quest_id': recurringQuestId,
        'scheduled_date': scheduledDate,
      };
}

/// Fila de evidencia enviada por el hijo.
class EvidenceRow {
  const EvidenceRow({
    required this.id,
    required this.assignmentId,
    required this.type,
    required this.textContent,
    required this.photoBase64,
    required this.fileName,
    required this.mimeType,
    required this.createdAt,
  });

  final String id;
  final String assignmentId;
  final String type;
  final String? textContent;
  final String? photoBase64;
  final String? fileName;
  final String? mimeType;
  final DateTime createdAt;

  factory EvidenceRow.fromMap(Map<String, Object?> map) => EvidenceRow(
        id: map['id']! as String,
        assignmentId: map['assignment_id']! as String,
        type: map['type']! as String,
        textContent: map['text_content'] as String?,
        photoBase64: map['photo_base64'] as String?,
        fileName: map['file_name'] as String?,
        mimeType: map['mime_type'] as String?,
        createdAt: DateTime.parse(map['created_at']! as String),
      );

  Map<String, Object?> toInsertMap() => {
        'id': id,
        'assignment_id': assignmentId,
        'type': type,
        'text_content': textContent,
        'photo_base64': photoBase64,
        'file_name': fileName,
        'mime_type': mimeType,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Join quest + assignment para listados.
class QuestAssignmentDetailRow {
  const QuestAssignmentDetailRow({
    required this.assignment,
    required this.quest,
    required this.childName,
  });

  final QuestAssignmentRow assignment;
  final QuestRow quest;
  final String childName;
}
