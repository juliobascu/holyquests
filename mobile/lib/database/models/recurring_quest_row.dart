/// Plantilla de misión que se repite (diaria, etc.).
class RecurringQuestRow {
  const RecurringQuestRow({
    required this.id,
    required this.childProfileId,
    required this.title,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.coinReward,
    required this.icon,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String childProfileId;
  final String title;
  final String description;
  final String category;
  final int xpReward;
  final int coinReward;
  final String icon;
  final bool isActive;
  final DateTime createdAt;

  factory RecurringQuestRow.fromMap(Map<String, Object?> map) =>
      RecurringQuestRow(
        id: map['id']! as String,
        childProfileId: map['child_profile_id']! as String,
        title: map['title']! as String,
        description: map['description']! as String,
        category: map['category']! as String,
        xpReward: map['xp_reward']! as int,
        coinReward: map['coin_reward']! as int,
        icon: map['icon']! as String,
        isActive: (map['is_active']! as int) == 1,
        createdAt: DateTime.parse(map['created_at']! as String),
      );

  Map<String, Object?> toInsertMap() => {
        'id': id,
        'child_profile_id': childProfileId,
        'title': title,
        'description': description,
        'category': category,
        'xp_reward': xpReward,
        'coin_reward': coinReward,
        'icon': icon,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };
}
