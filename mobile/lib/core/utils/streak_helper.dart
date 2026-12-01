/// Calcula racha diaria y escudo semanal al completar una misión.
abstract final class StreakHelper {
  static StreakUpdate compute({
    required int currentStreak,
    required int streakShields,
    required String? streakShieldWeek,
    required String? lastActivityDate,
    required DateTime now,
  }) {
    final today = _dateKey(now);
    if (lastActivityDate == today) {
      return StreakUpdate(
        streak: currentStreak,
        streakShields: streakShields,
        streakShieldWeek: streakShieldWeek ?? weekKey(now),
        lastActivityDate: today,
      );
    }

    final week = weekKey(now);
    var shields = streakShields;
    if (streakShieldWeek != week) {
      shields = 1;
    }

    var streak = currentStreak;
    if (lastActivityDate == null) {
      streak = 1;
    } else {
      final last = DateTime.parse('${lastActivityDate}T00:00:00');
      final diff = now.difference(last).inDays;
      if (diff == 1) {
        streak = currentStreak + 1;
      } else if (diff == 2 && shields > 0) {
        shields--;
        streak = currentStreak + 1;
      } else {
        streak = 1;
      }
    }

    return StreakUpdate(
      streak: streak,
      streakShields: shields,
      streakShieldWeek: week,
      lastActivityDate: today,
    );
  }

  static String weekKey(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    return '${monday.year}-W${_isoWeek(monday)}';
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static int _isoWeek(DateTime date) {
    final thursday = date.add(Duration(days: 4 - (date.weekday % 7)));
    final yearStart = DateTime(thursday.year, 1, 1);
    return ((thursday.difference(yearStart).inDays + 1) / 7).ceil();
  }
}

class StreakUpdate {
  const StreakUpdate({
    required this.streak,
    required this.streakShields,
    required this.streakShieldWeek,
    required this.lastActivityDate,
  });

  final int streak;
  final int streakShields;
  final String streakShieldWeek;
  final String lastActivityDate;
}
