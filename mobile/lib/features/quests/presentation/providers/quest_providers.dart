import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/database/datasources/quest_local_datasource.dart';
import 'package:kingdom_quest/database/datasources/achievement_local_datasource.dart';
import 'package:kingdom_quest/features/achievements/domain/services/achievement_service.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';
import 'package:kingdom_quest/features/quests/data/repositories/quest_repository_impl.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/database/datasources/recurring_quest_local_datasource.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/features/quests/domain/entities/recurring_quest_entity.dart';
import 'package:kingdom_quest/features/quests/domain/repositories/quest_repository.dart';

/// Tick para refrescar listas tras mutaciones.
final dataRefreshProvider = StateProvider<int>((ref) => 0);

void refreshData(WidgetRef ref) {
  ref.read(dataRefreshProvider.notifier).state++;
}

final questLocalDataSourceProvider = Provider<QuestLocalDataSource>((ref) {
  return QuestLocalDataSource(ref.watch(databaseHelperProvider));
});

final recurringQuestLocalDataSourceProvider =
    Provider<RecurringQuestLocalDataSource>((ref) {
  return RecurringQuestLocalDataSource(ref.watch(databaseHelperProvider));
});

final questRepositoryProvider = Provider<QuestRepository>((ref) {
  return QuestRepositoryImpl(
    ref.watch(questLocalDataSourceProvider),
    ref.watch(recurringQuestLocalDataSourceProvider),
    AchievementService(
      achievementDataSource: AchievementLocalDataSource(
        ref.watch(databaseHelperProvider),
      ),
      questDataSource: ref.watch(questLocalDataSourceProvider),
      childDataSource: ref.watch(childProfileLocalDataSourceProvider),
    ),
  );
});

/// Misiones visibles en el tablero del gremio (hijo).
final childGuildBoardProvider =
    FutureProvider.family<List<QuestAssignmentEntity>, String>(
  (ref, childId) async {
    ref.watch(dataRefreshProvider);
    final all =
        await ref.read(questRepositoryProvider).getAssignmentsForChild(childId);
    final board = all.where((q) => q.showOnGuildBoard).toList();
    board.sort(_guildBoardSort);
    return board;
  },
);

int _guildBoardSort(QuestAssignmentEntity a, QuestAssignmentEntity b) {
  if (a.isDaily != b.isDaily) return a.isDaily ? -1 : 1;
  final statusOrder = {
    QuestAssignmentStatus.pending: 0,
    QuestAssignmentStatus.accepted: 1,
    QuestAssignmentStatus.inReview: 2,
    QuestAssignmentStatus.rejected: 3,
    QuestAssignmentStatus.approved: 4,
  };
  final sa = statusOrder[a.status] ?? 9;
  final sb = statusOrder[b.status] ?? 9;
  if (sa != sb) return sa.compareTo(sb);
  return b.assignedAt.compareTo(a.assignedAt);
}

final childQuestsProvider =
    FutureProvider.family<List<QuestAssignmentEntity>, String>(
  (ref, childId) async {
    ref.watch(dataRefreshProvider);
    return ref.read(questRepositoryProvider).getAssignmentsForChild(childId);
  },
);

final pendingReviewsProvider = FutureProvider<List<QuestAssignmentEntity>>(
  (ref) async {
    ref.watch(dataRefreshProvider);
    return ref.read(questRepositoryProvider).getPendingReviews();
  },
);

final parentActiveQuestsProvider =
    FutureProvider<List<QuestAssignmentEntity>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(questRepositoryProvider).getActiveAssignmentsForParent();
});

final parentRecurringQuestsProvider =
    FutureProvider<List<RecurringQuestEntity>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(questRepositoryProvider).getRecurringQuestsForParent();
});

/// Detalle de una asignación por ID (estable — no recrear en build).
final questAssignmentProvider =
    FutureProvider.family<QuestAssignmentEntity?, String>(
  (ref, assignmentId) async {
    ref.watch(dataRefreshProvider);
    return ref.read(questRepositoryProvider).getAssignment(assignmentId);
  },
);

/// Evidencias de una asignación.
final questEvidencesProvider =
    FutureProvider.family<List<EvidenceEntity>, String>(
  (ref, assignmentId) async {
    ref.watch(dataRefreshProvider);
    return ref.read(questRepositoryProvider).getEvidences(assignmentId);
  },
);

final activeChildProfileProvider = FutureProvider((ref) async {
  ref.watch(dataRefreshProvider);
  final session = ref.watch(activeChildSessionProvider);
  if (session == null) return null;
  return ref.read(childProfileRepositoryProvider).getById(session.id);
});
