/// Entidad de recompensa del catálogo familiar.
class RewardEntity {
  const RewardEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.coinCost,
    required this.icon,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final int coinCost;
  final String icon;
  final bool isActive;
  final DateTime createdAt;
}

/// Entidad de canje solicitado por el hijo.
class RedemptionEntity {
  const RedemptionEntity({
    required this.id,
    required this.rewardId,
    required this.childProfileId,
    required this.childName,
    required this.rewardTitle,
    required this.rewardDescription,
    required this.rewardIcon,
    required this.coinCost,
    required this.status,
    required this.requestedAt,
    required this.resolvedAt,
  });

  final String id;
  final String rewardId;
  final String childProfileId;
  final String childName;
  final String rewardTitle;
  final String rewardDescription;
  final String rewardIcon;
  final int coinCost;
  final String status;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  bool get isPending => status == 'pending';
  bool get isFulfilled => status == 'fulfilled';
  bool get isCancelled => status == 'cancelled';
}
