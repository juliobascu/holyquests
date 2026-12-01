import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/database/datasources/achievement_local_datasource.dart';
import 'package:kingdom_quest/database/datasources/reward_local_datasource.dart';
import 'package:kingdom_quest/features/achievements/domain/services/achievement_service.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';
import 'package:kingdom_quest/features/quests/presentation/providers/quest_providers.dart';
import 'package:kingdom_quest/features/rewards/data/repositories/reward_repository_impl.dart';
import 'package:kingdom_quest/features/rewards/domain/entities/reward_entity.dart';
import 'package:kingdom_quest/features/rewards/domain/repositories/reward_repository.dart';

final rewardLocalDataSourceProvider = Provider<RewardLocalDataSource>((ref) {
  return RewardLocalDataSource(ref.watch(databaseHelperProvider));
});

final rewardRepositoryProvider = Provider<RewardRepository>((ref) {
  return RewardRepositoryImpl(
    ref.watch(rewardLocalDataSourceProvider),
    AchievementService(
      achievementDataSource: AchievementLocalDataSource(
        ref.watch(databaseHelperProvider),
      ),
      questDataSource: ref.watch(questLocalDataSourceProvider),
      childDataSource: ref.watch(childProfileLocalDataSourceProvider),
    ),
  );
});

final activeRewardsProvider = FutureProvider<List<RewardEntity>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(rewardRepositoryProvider).getActiveRewards();
});

final pendingRedemptionsProvider =
    FutureProvider<List<RedemptionEntity>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(rewardRepositoryProvider).getPendingRedemptions();
});

final childRedemptionsProvider =
    FutureProvider.family<List<RedemptionEntity>, String>((ref, childId) async {
  ref.watch(dataRefreshProvider);
  return ref.read(rewardRepositoryProvider).getRedemptionsForChild(childId);
});

final allRedemptionsProvider = FutureProvider<List<RedemptionEntity>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(rewardRepositoryProvider).getAllRedemptions();
});
