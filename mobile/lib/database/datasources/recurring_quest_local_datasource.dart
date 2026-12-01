import 'package:kingdom_quest/database/models/recurring_quest_row.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../database_helper.dart';

/// Genera instancias diarias desde plantillas recurrentes.
class RecurringQuestLocalDataSource {
  RecurringQuestLocalDataSource(this._helper);

  final DatabaseHelper _helper;
  static const _uuid = Uuid();

  Future<void> insertRecurring(RecurringQuestRow row) async {
    final db = await _helper.database;
    await db.insert('recurring_quests', row.toInsertMap());
  }

  Future<List<RecurringQuestRow>> getActiveForChild(String childId) async {
    final db = await _helper.database;
    final rows = await db.query(
      'recurring_quests',
      where: 'child_profile_id = ? AND is_active = 1',
      whereArgs: [childId],
    );
    return rows.map(RecurringQuestRow.fromMap).toList();
  }

  Future<void> spawnDailyQuestsForChild(String childId) async {
    final templates = await getActiveForChild(childId);
    if (templates.isEmpty) return;

    final today = _todayKey();
    final db = await _helper.database;

    for (final template in templates) {
      final exists = Sqflite.firstIntValue(await db.rawQuery(
            '''
            SELECT COUNT(*) as c FROM quest_assignments
            WHERE recurring_quest_id = ? AND scheduled_date = ?
            ''',
            [template.id, today],
          )) ??
          0;
      if (exists > 0) continue;
      await _spawnInstance(db, template, today);
    }
  }

  Future<void> spawnTodayForTemplate(RecurringQuestRow template) async {
    final db = await _helper.database;
    await _spawnInstance(db, template, _todayKey());
  }

  Future<List<Map<String, Object?>>> getAllWithChildNames() async {
    final db = await _helper.database;
    return db.rawQuery('''
      SELECT rq.*, c.name as child_name
      FROM recurring_quests rq
      JOIN child_profiles c ON c.id = rq.child_profile_id
      WHERE c.is_active = 1
      ORDER BY rq.is_active DESC, rq.created_at DESC
    ''');
  }

  Future<void> setActive(String recurringQuestId, bool isActive) async {
    final db = await _helper.database;
    await db.update(
      'recurring_quests',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [recurringQuestId],
    );
  }

  Future<void> _spawnInstance(
    Database db,
    RecurringQuestRow template,
    String scheduledDate,
  ) async {
    final now = DateTime.now();
    final questId = _uuid.v4();
    final assignmentId = _uuid.v4();

    await db.transaction((txn) async {
      await txn.insert('quests', {
        'id': questId,
        'title': template.title,
        'description': template.description,
        'category': template.category,
        'xp_reward': template.xpReward,
        'coin_reward': template.coinReward,
        'icon': template.icon,
        'created_at': now.toIso8601String(),
      });
      await txn.insert('quest_assignments', {
        'id': assignmentId,
        'quest_id': questId,
        'child_profile_id': template.childProfileId,
        'status': 'pending',
        'review_comment': null,
        'assigned_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'recurring_quest_id': template.id,
        'scheduled_date': scheduledDate,
      });
    });
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
