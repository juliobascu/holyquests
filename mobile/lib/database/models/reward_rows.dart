/// Fila de recompensa en SQLite.
class RewardRow {
  const RewardRow({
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

  factory RewardRow.fromMap(Map<String, Object?> map) => RewardRow(
        id: map['id']! as String,
        title: map['title']! as String,
        description: map['description']! as String,
        coinCost: map['coin_cost']! as int,
        icon: map['icon']! as String,
        isActive: (map['is_active']! as int) == 1,
        createdAt: DateTime.parse(map['created_at']! as String),
      );

  Map<String, Object?> toInsertMap() => {
        'id': id,
        'title': title,
        'description': description,
        'coin_cost': coinCost,
        'icon': icon,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Fila de canje de recompensa.
class RewardRedemptionRow {
  const RewardRedemptionRow({
    required this.id,
    required this.rewardId,
    required this.childProfileId,
    required this.status,
    required this.requestedAt,
    required this.resolvedAt,
  });

  final String id;
  final String rewardId;
  final String childProfileId;
  final String status;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  factory RewardRedemptionRow.fromMap(Map<String, Object?> map) =>
      RewardRedemptionRow(
        id: map['id']! as String,
        rewardId: map['reward_id']! as String,
        childProfileId: map['child_profile_id']! as String,
        status: map['status']! as String,
        requestedAt: DateTime.parse(map['requested_at']! as String),
        resolvedAt: map['resolved_at'] != null
            ? DateTime.parse(map['resolved_at']! as String)
            : null,
      );
}

/// Canje con datos de recompensa e hijo.
class RedemptionDetailRow {
  const RedemptionDetailRow({
    required this.redemption,
    required this.reward,
    required this.childName,
  });

  final RewardRedemptionRow redemption;
  final RewardRow reward;
  final String childName;
}
