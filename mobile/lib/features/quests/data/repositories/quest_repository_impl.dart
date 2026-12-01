import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/database/datasources/quest_local_datasource.dart';
import 'package:kingdom_quest/database/datasources/recurring_quest_local_datasource.dart';
import 'package:kingdom_quest/database/models/quest_rows.dart';
import 'package:kingdom_quest/database/models/recurring_quest_row.dart';
import 'package:kingdom_quest/features/quests/domain/entities/recurring_quest_entity.dart';
import 'package:kingdom_quest/features/achievements/domain/services/achievement_service.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/evidence_file_input.dart';
import '../../domain/entities/quest_entities.dart';
import '../../domain/repositories/quest_repository.dart';

/// Implementación SQLite del repositorio de Quests.
class QuestRepositoryImpl implements QuestRepository {
  QuestRepositoryImpl(
    this._dataSource,
    this._recurringDataSource,
    this._achievementService,
  );

  final QuestLocalDataSource _dataSource;
  final RecurringQuestLocalDataSource _recurringDataSource;
  final AchievementService _achievementService;
  static const _uuid = Uuid();

  @override
  Future<void> ensureDailyQuests(String childId) =>
      _recurringDataSource.spawnDailyQuestsForChild(childId);

  @override
  Future<QuestAssignmentEntity> createQuest({
    required String title,
    required String description,
    required String category,
    required int xpReward,
    required int coinReward,
    required String childProfileId,
    bool isDaily = false,
  }) async {
    final now = DateTime.now();
    final icon = _iconForCategory(category);

    if (isDaily) {
      final recurringId = _uuid.v4();
      final template = RecurringQuestRow(
        id: recurringId,
        childProfileId: childProfileId,
        title: title.trim(),
        description: description.trim(),
        category: category,
        xpReward: xpReward,
        coinReward: coinReward,
        icon: icon,
        isActive: true,
        createdAt: now,
      );
      await _recurringDataSource.insertRecurring(template);
      await _recurringDataSource.spawnTodayForTemplate(template);
      final rows = await _dataSource.getAssignmentsForChild(childProfileId);
      final spawned = rows.firstWhere(
        (r) => r.assignment.recurringQuestId == recurringId,
        orElse: () => throw StateError('CREATE_DAILY_QUEST_FAILED'),
      );
      return _toEntity(spawned);
    }

    final questId = _uuid.v4();
    final assignmentId = _uuid.v4();
    await _dataSource.createQuestWithAssignment(
      quest: QuestRow(
        id: questId,
        title: title.trim(),
        description: description.trim(),
        category: category,
        xpReward: xpReward,
        coinReward: coinReward,
        icon: icon,
        createdAt: now,
      ),
      assignment: QuestAssignmentRow(
        id: assignmentId,
        questId: questId,
        childProfileId: childProfileId,
        status: QuestAssignmentStatus.pending.code,
        reviewComment: null,
        assignedAt: now,
        updatedAt: now,
      ),
    );

    final created = await getAssignment(assignmentId);
    if (created == null) throw StateError('CREATE_QUEST_FAILED');
    return created;
  }

  @override
  Future<List<QuestAssignmentEntity>> getAssignmentsForChild(
    String childId,
  ) async {
    await ensureDailyQuests(childId);
    final rows = await _dataSource.getAssignmentsForChild(childId);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<QuestAssignmentEntity>> getPendingReviews() async {
    final rows = await _dataSource.getAssignmentsByStatus('in_review');
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<QuestAssignmentEntity>> getActiveAssignmentsForParent() async {
    final children = await _dataSource.getActiveChildIds();
    for (final childId in children) {
      await ensureDailyQuests(childId);
    }
    final rows = await _dataSource.getActiveAssignmentsForParent();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<RecurringQuestEntity>> getRecurringQuestsForParent() async {
    final maps = await _recurringDataSource.getAllWithChildNames();
    return maps.map(_toRecurringEntity).toList();
  }

  @override
  Future<void> setRecurringQuestActive(
    String recurringQuestId,
    bool isActive,
  ) async {
    await _recurringDataSource.setActive(recurringQuestId, isActive);
  }

  @override
  Future<QuestAssignmentEntity?> getAssignment(String assignmentId) async {
    final row = await _dataSource.getAssignmentDetail(assignmentId);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<EvidenceEntity>> getEvidences(String assignmentId) async {
    final rows = await _dataSource.getEvidences(assignmentId);
    return rows.map(_toEvidenceEntity).toList();
  }

  @override
  Future<void> acceptQuest(String assignmentId) async {
    await _dataSource.updateAssignmentStatus(
      assignmentId,
      QuestAssignmentStatus.accepted.code,
    );
  }

  @override
  Future<void> submitEvidence({
    required String assignmentId,
    String? text,
    List<EvidenceFileInput> files = const [],
  }) async {
    final detail = await _dataSource.getAssignmentDetail(assignmentId);
    if (detail == null) return;

    final now = DateTime.now();
    if (text != null && text.trim().isNotEmpty) {
      await _dataSource.insertEvidence(EvidenceRow(
        id: _uuid.v4(),
        assignmentId: assignmentId,
        type: 'text',
        textContent: text.trim(),
        photoBase64: null,
        fileName: null,
        mimeType: null,
        createdAt: now,
      ));
    }
    for (final file in files) {
      await _dataSource.insertEvidence(EvidenceRow(
        id: _uuid.v4(),
        assignmentId: assignmentId,
        type: file.type,
        textContent: null,
        photoBase64: file.base64,
        fileName: file.fileName,
        mimeType: file.mimeType,
        createdAt: now,
      ));
    }
    await _dataSource.updateAssignmentStatus(
      assignmentId,
      QuestAssignmentStatus.inReview.code,
    );

    if (files.isNotEmpty) {
      await _achievementService.afterEvidenceSubmitted(
        detail.assignment.childProfileId,
      );
    }
  }

  @override
  Future<List<String>> approveQuest(String assignmentId) async {
    final detail = await _dataSource.getAssignmentDetail(assignmentId);
    if (detail == null) return [];

    await _dataSource.applyRewards(
      childId: detail.assignment.childProfileId,
      xp: detail.quest.xpReward,
      coins: detail.quest.coinReward,
    );
    await _dataSource.updateAssignmentStatus(
      assignmentId,
      QuestAssignmentStatus.approved.code,
    );
    return _achievementService.afterQuestApproved(
      detail.assignment.childProfileId,
    );
  }

  @override
  Future<void> rejectQuest(String assignmentId, {String? comment}) async {
    await _dataSource.updateAssignmentStatus(
      assignmentId,
      QuestAssignmentStatus.rejected.code,
      reviewComment: comment,
    );
  }

  EvidenceEntity _toEvidenceEntity(EvidenceRow e) => EvidenceEntity(
        id: e.id,
        assignmentId: e.assignmentId,
        type: e.type,
        textContent: e.textContent,
        photoBase64: e.photoBase64,
        fileName: e.fileName,
        mimeType: e.mimeType,
        createdAt: e.createdAt,
      );

  QuestAssignmentEntity _toEntity(QuestAssignmentDetailRow row) {
    return QuestAssignmentEntity(
      assignmentId: row.assignment.id,
      questId: row.quest.id,
      childProfileId: row.assignment.childProfileId,
      childName: row.childName,
      title: row.quest.title,
      description: row.quest.description,
      category: row.quest.category,
      xpReward: row.quest.xpReward,
      coinReward: row.quest.coinReward,
      icon: row.quest.icon,
      status: QuestAssignmentStatus.fromCode(row.assignment.status),
      reviewComment: row.assignment.reviewComment,
      assignedAt: row.assignment.assignedAt,
      updatedAt: row.assignment.updatedAt,
      recurringQuestId: row.assignment.recurringQuestId,
      scheduledDate: row.assignment.scheduledDate,
    );
  }

  String _iconForCategory(String category) {
    for (final item in QuestConstants.categories) {
      if (item.$1 == category) return item.$2;
    }
    return '📜';
  }

  RecurringQuestEntity _toRecurringEntity(Map<String, Object?> map) {
    final row = RecurringQuestRow.fromMap(map);
    return RecurringQuestEntity(
      id: row.id,
      childProfileId: row.childProfileId,
      childName: map['child_name']! as String,
      title: row.title,
      description: row.description,
      category: row.category,
      xpReward: row.xpReward,
      coinReward: row.coinReward,
      icon: row.icon,
      isActive: row.isActive,
    );
  }
}
