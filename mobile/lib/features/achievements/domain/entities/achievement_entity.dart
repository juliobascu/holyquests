import 'package:kingdom_quest/core/constants/achievement_definitions.dart';



/// Logro desbloqueado o bloqueado para un héroe.

class AchievementEntity {

  const AchievementEntity({

    required this.code,

    required this.icon,

    required this.isUnlocked,

    required this.unlockedAt,

  });



  final String code;

  final String icon;

  final bool isUnlocked;

  final DateTime? unlockedAt;



  factory AchievementEntity.fromDefinition({

    required AchievementDefinition definition,

    required bool isUnlocked,

    DateTime? unlockedAt,

  }) {

    return AchievementEntity(

      code: definition.code,

      icon: definition.icon,

      isUnlocked: isUnlocked,

      unlockedAt: unlockedAt,

    );

  }

}


