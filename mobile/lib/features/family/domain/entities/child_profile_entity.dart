/// Entidad de dominio: perfil de hijo aventurero.
class ChildProfileEntity {
  const ChildProfileEntity({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    required this.level,
    required this.currentXp,
    required this.coins,
    required this.streak,
    required this.streakShields,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String avatarEmoji;
  final int level;
  final int currentXp;
  final int coins;
  final int streak;
  final int streakShields;
  final DateTime createdAt;

  int get xpForNextLevel => level * 100;

  double get xpProgress {
    if (xpForNextLevel <= 0) return 0;
    return (currentXp / xpForNextLevel).clamp(0.0, 1.0);
  }
}
