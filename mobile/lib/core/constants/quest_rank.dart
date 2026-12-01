import 'package:flutter/material.dart';

/// Rango de dificultad estilo RPG (sello de cera).
enum QuestRank {
  f(20, 5, Color(0xFF8B7355)),
  d(40, 10, Color(0xFF6B8E9B)),
  c(60, 15, Color(0xFF4CAF7A)),
  b(100, 25, Color(0xFF5B8DEF)),
  a(150, 50, Color(0xFFD4A853));

  const QuestRank(this.xpReward, this.coinReward, this.sealColor);

  final int xpReward;
  final int coinReward;
  final Color sealColor;

  String get letter => name.toUpperCase();

  static QuestRank fromXpReward(int xp) {
    if (xp >= QuestRank.a.xpReward) return QuestRank.a;
    if (xp >= QuestRank.b.xpReward) return QuestRank.b;
    if (xp >= QuestRank.c.xpReward) return QuestRank.c;
    if (xp >= QuestRank.d.xpReward) return QuestRank.d;
    return QuestRank.f;
  }
}

/// Título del héroe según nivel.
abstract final class HeroTitleHelper {
  static String titleForLevel(int level, String locale) {
    if (locale.startsWith('en')) {
      if (level >= 7) return 'Legend';
      if (level >= 5) return 'Champion';
      if (level >= 3) return 'Knight';
      return 'Squire';
    }
    if (level >= 7) return 'Leyenda';
    if (level >= 5) return 'Campeón';
    if (level >= 3) return 'Caballero';
    return 'Escudero';
  }
}
