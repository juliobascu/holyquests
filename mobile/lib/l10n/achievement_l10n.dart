import 'app_localizations.dart';

/// Textos de logros según código.
extension AchievementL10n on AppLocalizations {
  String achievementTitle(String code) => switch (code) {
        'first_quest' => achievementFirstQuestTitle,
        'quests_5' => achievementQuests5Title,
        'quests_10' => achievementQuests10Title,
        'streak_3' => achievementStreak3Title,
        'streak_7' => achievementStreak7Title,
        'first_file' => achievementFirstFileTitle,
        'first_redeem' => achievementFirstRedeemTitle,
        _ => code,
      };

  String achievementDescription(String code) => switch (code) {
        'first_quest' => achievementFirstQuestDesc,
        'quests_5' => achievementQuests5Desc,
        'quests_10' => achievementQuests10Desc,
        'streak_3' => achievementStreak3Desc,
        'streak_7' => achievementStreak7Desc,
        'first_file' => achievementFirstFileDesc,
        'first_redeem' => achievementFirstRedeemDesc,
        _ => '',
      };
}
