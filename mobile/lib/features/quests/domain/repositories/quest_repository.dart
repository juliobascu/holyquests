import '../entities/evidence_file_input.dart';
import '../entities/quest_entities.dart';
import '../entities/recurring_quest_entity.dart';

/// Contrato del repositorio de Quests.
abstract class QuestRepository {
  Future<QuestAssignmentEntity> createQuest({
    required String title,
    required String description,
    required String category,
    required int xpReward,
    required int coinReward,
    required String childProfileId,
    bool isDaily = false,
  });

  Future<void> ensureDailyQuests(String childId);

  Future<List<QuestAssignmentEntity>> getAssignmentsForChild(String childId);

  Future<List<QuestAssignmentEntity>> getPendingReviews();

  Future<List<QuestAssignmentEntity>> getActiveAssignmentsForParent();

  Future<List<RecurringQuestEntity>> getRecurringQuestsForParent();

  Future<void> setRecurringQuestActive(String recurringQuestId, bool isActive);

  Future<QuestAssignmentEntity?> getAssignment(String assignmentId);

  Future<List<EvidenceEntity>> getEvidences(String assignmentId);

  Future<void> acceptQuest(String assignmentId);

  Future<void> submitEvidence({
    required String assignmentId,
    String? text,
    List<EvidenceFileInput> files = const [],
  });

  Future<List<String>> approveQuest(String assignmentId);

  Future<void> rejectQuest(String assignmentId, {String? comment});
}
