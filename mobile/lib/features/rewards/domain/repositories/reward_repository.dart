import '../entities/reward_entity.dart';

/// Contrato del repositorio de recompensas.
abstract class RewardRepository {
  Future<RewardEntity> createReward({
    required String title,
    required String description,
    required int coinCost,
    required String icon,
  });

  Future<List<RewardEntity>> getActiveRewards();

  Future<void> deactivateReward(String id);

  Future<List<RedemptionEntity>> getPendingRedemptions();

  Future<List<RedemptionEntity>> getRedemptionsForChild(String childId);

  Future<List<RedemptionEntity>> getAllRedemptions();

  Future<void> redeemReward({
    required String rewardId,
    required String childProfileId,
  });

  Future<List<String>> fulfillRedemption(String redemptionId);

  Future<void> cancelRedemption(String redemptionId);
}
