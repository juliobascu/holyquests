import 'package:kingdom_quest/core/demo/demo_seed_constants.dart';
import 'package:kingdom_quest/core/utils/pin_hasher.dart';
import 'package:kingdom_quest/database/database_helper.dart';
import 'package:kingdom_quest/database/datasources/app_settings_local_datasource.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

/// Carga un reino demo cuando la base de datos está vacía.
class DemoSeedService {
  DemoSeedService(this._helper);

  final DatabaseHelper _helper;
  static const _uuid = Uuid();

  Future<bool> seedIfEmpty() async {
    final db = await _helper.database;
    final childCount = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) as c FROM child_profiles WHERE is_active = 1',
          ),
        ) ??
        0;
    final rewardCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) as c FROM rewards'),
        ) ??
        0;
    if (childCount > 0 || rewardCount > 0) return false;

    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));

    await db.transaction((txn) async {
      await _insertChildren(txn, today, yesterday);
      final rewardIds = await _insertRewards(txn, now);
      await _insertQuests(txn, now);
      await _insertRedemptions(txn, now, rewardIds);
      await _insertAchievements(txn, now);
    });

    await AppSettingsLocalDataSource(_helper).setValue(
      DemoSeedConstants.settingsKey,
      '1',
    );
    return true;
  }

  Future<void> _insertChildren(
    Transaction txn,
    String today,
    String yesterday,
  ) async {
    await txn.insert('child_profiles', {
      'id': DemoSeedConstants.mateoId,
      'name': DemoSeedConstants.mateoName,
      'pin_hash': PinHasher.hash(DemoSeedConstants.mateoPin),
      'avatar_emoji': '🛡️',
      'level': 2,
      'current_xp': 45,
      'coins': 35,
      'streak': 2,
      'last_activity_date': yesterday,
      'streak_shields': 1,
      'streak_shield_week': _weekKey(DateTime.now()),
      'created_at': DateTime.now().toIso8601String(),
      'is_active': 1,
    });
    await txn.insert('child_profiles', {
      'id': DemoSeedConstants.sofiaId,
      'name': DemoSeedConstants.sofiaName,
      'pin_hash': PinHasher.hash(DemoSeedConstants.sofiaPin),
      'avatar_emoji': '⚔️',
      'level': 1,
      'current_xp': 20,
      'coins': 80,
      'streak': 0,
      'last_activity_date': null,
      'streak_shields': 1,
      'streak_shield_week': null,
      'created_at': DateTime.now().toIso8601String(),
      'is_active': 1,
    });
  }

  Future<Map<String, String>> _insertRewards(
    Transaction txn,
    DateTime now,
  ) async {
    final items = [
      ('demo-reward-helado', 'Helado especial', 'Un helado a elegir', 25, '🍦'),
      ('demo-reward-games', '30 min videojuegos', 'Media hora de juego', 40, '🎮'),
      ('demo-reward-movie', 'Noche de película', 'Elige la película familiar', 35, '🎬'),
      ('demo-reward-park', 'Salida al parque', 'Tarde en el parque', 50, '⚽'),
    ];
    for (final item in items) {
      await txn.insert('rewards', {
        'id': item.$1,
        'title': item.$2,
        'description': item.$3,
        'coin_cost': item.$4,
        'icon': item.$5,
        'is_active': 1,
        'created_at': now.toIso8601String(),
      });
    }
    return {
      'helado': 'demo-reward-helado',
      'games': 'demo-reward-games',
    };
  }

  Future<void> _insertQuests(Transaction txn, DateTime now) async {
    final today = _dateKey(now);
    final approvedQuestId = _uuid.v4();
    final approvedAssignmentId = _uuid.v4();
    await txn.insert('quests', {
      'id': approvedQuestId,
      'title': 'Orar antes de dormir',
      'description': 'Rezar en familia antes de ir a la cama.',
      'category': 'spiritual',
      'xp_reward': 50,
      'coin_reward': 10,
      'icon': '📖',
      'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
    });
    await txn.insert('quest_assignments', {
      'id': approvedAssignmentId,
      'quest_id': approvedQuestId,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'approved',
      'review_comment': null,
      'assigned_at': now.subtract(const Duration(days: 3)).toIso8601String(),
      'updated_at': now.subtract(const Duration(days: 2)).toIso8601String(),
    });

    final acceptedQuestId = _uuid.v4();
    await txn.insert('quests', {
      'id': acceptedQuestId,
      'title': 'Ayudar en la cocina',
      'description': 'Secar platos o poner la mesa sin que te lo pidan.',
      'category': 'family',
      'xp_reward': 30,
      'coin_reward': 5,
      'icon': '🏠',
      'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
    });
    await txn.insert('quest_assignments', {
      'id': _uuid.v4(),
      'quest_id': acceptedQuestId,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'accepted',
      'review_comment': null,
      'assigned_at': now.subtract(const Duration(days: 1)).toIso8601String(),
      'updated_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
    });

    const dailyRecurringId = 'demo-recurring-bible';
    await txn.insert('recurring_quests', {
      'id': dailyRecurringId,
      'child_profile_id': DemoSeedConstants.mateoId,
      'title': 'Leer la Biblia 15 min',
      'description': 'Lectura diaria tranquila, solo 15 minutos.',
      'category': 'spiritual',
      'xp_reward': 40,
      'coin_reward': 8,
      'icon': '📖',
      'is_active': 1,
      'created_at': now.subtract(const Duration(days: 7)).toIso8601String(),
    });
    final dailyQuestId = _uuid.v4();
    final dailyAssignmentId = _uuid.v4();
    await txn.insert('quests', {
      'id': dailyQuestId,
      'title': 'Leer la Biblia 15 min',
      'description': 'Lectura diaria tranquila, solo 15 minutos.',
      'category': 'spiritual',
      'xp_reward': 40,
      'coin_reward': 8,
      'icon': '📖',
      'created_at': now.toIso8601String(),
    });
    await txn.insert('quest_assignments', {
      'id': dailyAssignmentId,
      'quest_id': dailyQuestId,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'pending',
      'review_comment': null,
      'assigned_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
      'recurring_quest_id': dailyRecurringId,
      'scheduled_date': today,
    });

    final reviewQuestId = _uuid.v4();
    final reviewAssignmentId = _uuid.v4();
    await txn.insert('quests', {
      'id': reviewQuestId,
      'title': 'Terminar tarea de matemáticas',
      'description': 'Completar los ejercicios del cuaderno.',
      'category': 'study',
      'xp_reward': 60,
      'coin_reward': 15,
      'icon': '📚',
      'created_at': now.subtract(const Duration(hours: 8)).toIso8601String(),
    });
    await txn.insert('quest_assignments', {
      'id': reviewAssignmentId,
      'quest_id': reviewQuestId,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'in_review',
      'review_comment': null,
      'assigned_at': now.subtract(const Duration(hours: 8)).toIso8601String(),
      'updated_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
    });
    await txn.insert('evidences', {
      'id': _uuid.v4(),
      'assignment_id': reviewAssignmentId,
      'type': 'text',
      'text_content':
          'Terminé los 10 ejercicios. Me costó el 7 pero lo logré con la ayuda de mamá.',
      'photo_base64': null,
      'file_name': null,
      'mime_type': null,
      'created_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
    });

    final sofiaQuestId = _uuid.v4();
    await txn.insert('quests', {
      'id': sofiaQuestId,
      'title': 'Ordenar su habitación',
      'description': 'Cama hecha, juguetes guardados y ropa en su lugar.',
      'category': 'responsibility',
      'xp_reward': 35,
      'coin_reward': 7,
      'icon': '⚔️',
      'created_at': now.toIso8601String(),
    });
    await txn.insert('quest_assignments', {
      'id': _uuid.v4(),
      'quest_id': sofiaQuestId,
      'child_profile_id': DemoSeedConstants.sofiaId,
      'status': 'pending',
      'review_comment': null,
      'assigned_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });
  }

  Future<void> _insertRedemptions(
    Transaction txn,
    DateTime now,
    Map<String, String> rewardIds,
  ) async {
    await txn.insert('reward_redemptions', {
      'id': _uuid.v4(),
      'reward_id': rewardIds['helado']!,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'pending',
      'requested_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
      'resolved_at': null,
    });
    await txn.insert('reward_redemptions', {
      'id': _uuid.v4(),
      'reward_id': rewardIds['games']!,
      'child_profile_id': DemoSeedConstants.mateoId,
      'status': 'fulfilled',
      'requested_at': now.subtract(const Duration(days: 5)).toIso8601String(),
      'resolved_at': now.subtract(const Duration(days: 4)).toIso8601String(),
    });
  }

  Future<void> _insertAchievements(Transaction txn, DateTime now) async {
    await txn.insert('achievement_unlocks', {
      'id': _uuid.v4(),
      'child_profile_id': DemoSeedConstants.mateoId,
      'achievement_code': 'first_quest',
      'unlocked_at': now.subtract(const Duration(days: 2)).toIso8601String(),
    });
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _weekKey(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    return '${monday.year}-W${_isoWeek(monday)}';
  }

  static int _isoWeek(DateTime date) {
    final thursday = date.add(Duration(days: 4 - (date.weekday % 7)));
    final yearStart = DateTime(thursday.year, 1, 1);
    return ((thursday.difference(yearStart).inDays + 1) / 7).ceil();
  }
}
