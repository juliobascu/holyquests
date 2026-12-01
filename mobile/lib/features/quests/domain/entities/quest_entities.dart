import 'package:kingdom_quest/core/constants/quest_constants.dart';

/// Entidad de dominio: Quest asignada a un hijo.
class QuestAssignmentEntity {
  const QuestAssignmentEntity({
    required this.assignmentId,
    required this.questId,
    required this.childProfileId,
    required this.childName,
    required this.title,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.coinReward,
    required this.icon,
    required this.status,
    required this.reviewComment,
    required this.assignedAt,
    required this.updatedAt,
    this.recurringQuestId,
    this.scheduledDate,
  });

  final String assignmentId;
  final String questId;
  final String childProfileId;
  final String childName;
  final String title;
  final String description;
  final String category;
  final int xpReward;
  final int coinReward;
  final String icon;
  final QuestAssignmentStatus status;
  final String? reviewComment;
  final DateTime assignedAt;
  final DateTime updatedAt;
  final String? recurringQuestId;
  final String? scheduledDate;

  bool get isDaily => recurringQuestId != null;

  bool get showOnGuildBoard {
    if (status != QuestAssignmentStatus.approved) return true;
    return _isToday(updatedAt);
  }

  static bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}

/// Entidad de evidencia.
class EvidenceEntity {
  const EvidenceEntity({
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

  bool get isText => type == 'text';
  bool get isPhoto => type == 'photo';
  bool get isVideo => type == 'video';
  bool get isFile => type == 'file';
  bool get hasBinary => photoBase64 != null && photoBase64!.isNotEmpty;
}
