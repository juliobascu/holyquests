import 'package:kingdom_quest/core/constants/reward_constants.dart';
import 'package:kingdom_quest/database/datasources/reward_local_datasource.dart';
import 'package:kingdom_quest/database/models/reward_rows.dart';
import 'package:kingdom_quest/features/achievements/domain/services/achievement_service.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/reward_entity.dart';
import '../../domain/repositories/reward_repository.dart';

/// Implementación SQLite del repositorio de recompensas.
class RewardRepositoryImpl implements RewardRepository {
  RewardRepositoryImpl(this._dataSource, this._achievementService);

  final RewardLocalDataSource _dataSource;
  final AchievementService _achievementService;
  static const _uuid = Uuid();

  @override
  Future<RewardEntity> createReward({
    required String title,
    required String description,
    required int coinCost,
    required String icon,
  }) async {
    final id = _uuid.v4();
    final row = RewardRow(
      id: id,
      title: title.trim(),
      description: description.trim(),
      coinCost: coinCost,
      icon: icon,
      isActive: true,
      createdAt: DateTime.now(),
    );
    await _dataSource.insertReward(row);
    return _toRewardEntity(row);
  }

  @override
  Future<List<RewardEntity>> getActiveRewards() async {
    final rows = await _dataSource.getActiveRewards();
    return rows.map(_toRewardEntity).toList();
  }

  @override
  Future<void> deactivateReward(String id) => _dataSource.deactivateReward(id);

  @override
  Future<List<RedemptionEntity>> getPendingRedemptions() async {
    final rows = await _dataSource.getPendingRedemptions();
    return rows.map(_toRedemptionEntity).toList();
  }

  @override
  Future<List<RedemptionEntity>> getRedemptionsForChild(String childId) async {
    final rows = await _dataSource.getRedemptionsForChild(childId);
    return rows.map(_toRedemptionEntity).toList();
  }

  @override
  Future<List<RedemptionEntity>> getAllRedemptions() async {
    final rows = await _dataSource.getAllRedemptions();
    return rows.map(_toRedemptionEntity).toList();
  }

  @override
  Future<void> redeemReward({
    required String rewardId,
    required String childProfileId,
  }) async {
    final reward = await _dataSource.getReward(rewardId);
    if (reward == null || !reward.isActive) {
      throw StateError('REWARD_NOT_FOUND');
    }

    await _dataSource.redeemReward(
      redemption: RewardRedemptionRow(
        id: _uuid.v4(),
        rewardId: rewardId,
        childProfileId: childProfileId,
        status: RewardConstants.redemptionPending,
        requestedAt: DateTime.now(),
        resolvedAt: null,
      ),
      coinCost: reward.coinCost,
    );
  }

  @override
  Future<List<String>> fulfillRedemption(String redemptionId) async {
    final childId = await _dataSource.getRedemptionChildId(redemptionId);
    await _dataSource.fulfillRedemption(redemptionId);
    if (childId == null) return [];
    return _achievementService.afterRedemptionFulfilled(childId);
  }

  @override
  Future<void> cancelRedemption(String redemptionId) =>
      _dataSource.cancelRedemption(redemptionId);

  RewardEntity _toRewardEntity(RewardRow row) => RewardEntity(
        id: row.id,
        title: row.title,
        description: row.description,
        coinCost: row.coinCost,
        icon: row.icon,
        isActive: row.isActive,
        createdAt: row.createdAt,
      );

  RedemptionEntity _toRedemptionEntity(RedemptionDetailRow row) =>
      RedemptionEntity(
        id: row.redemption.id,
        rewardId: row.redemption.rewardId,
        childProfileId: row.redemption.childProfileId,
        childName: row.childName,
        rewardTitle: row.reward.title,
        rewardDescription: row.reward.description,
        rewardIcon: row.reward.icon,
        coinCost: row.reward.coinCost,
        status: row.redemption.status,
        requestedAt: row.redemption.requestedAt,
        resolvedAt: row.redemption.resolvedAt,
      );
}
