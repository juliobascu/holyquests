/// Definiciones estáticas de logros del reino.
class AchievementDefinition {
  const AchievementDefinition({
    required this.code,
    required this.icon,
  });

  final String code;
  final String icon;
}

abstract final class AchievementDefinitions {
  static const all = [
    AchievementDefinition(code: 'first_quest', icon: '🏆'),
    AchievementDefinition(code: 'quests_5', icon: '⚔️'),
    AchievementDefinition(code: 'quests_10', icon: '👑'),
    AchievementDefinition(code: 'streak_3', icon: '🔥'),
    AchievementDefinition(code: 'streak_7', icon: '🛡️'),
    AchievementDefinition(code: 'first_file', icon: '📎'),
    AchievementDefinition(code: 'first_redeem', icon: '🎁'),
  ];

  static AchievementDefinition? byCode(String code) {
    for (final item in all) {
      if (item.code == code) return item;
    }
    return null;
  }
}
