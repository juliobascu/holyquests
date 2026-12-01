/// Plantilla de misión diaria/recurrente (vista padre).
class RecurringQuestEntity {
  const RecurringQuestEntity({
    required this.id,
    required this.childProfileId,
    required this.childName,
    required this.title,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.coinReward,
    required this.icon,
    required this.isActive,
  });

  final String id;
  final String childProfileId;
  final String childName;
  final String title;
  final String description;
  final String category;
  final int xpReward;
  final int coinReward;
  final String icon;
  final bool isActive;
}
