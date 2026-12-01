import 'package:kingdom_quest/core/utils/streak_helper.dart';

import 'package:sqflite/sqflite.dart';



import '../database_helper.dart';

import '../models/child_profile_row.dart';

import '../models/quest_rows.dart';



/// Data source SQLite para quests y asignaciones.

class QuestLocalDataSource {

  QuestLocalDataSource(this._helper);



  final DatabaseHelper _helper;



  Future<void> createQuestWithAssignment({

    required QuestRow quest,

    required QuestAssignmentRow assignment,

  }) async {

    final db = await _helper.database;

    await db.transaction((txn) async {

      await txn.insert('quests', quest.toInsertMap());

      await txn.insert('quest_assignments', assignment.toInsertMap());

    });

  }



  Future<List<QuestAssignmentDetailRow>> getAssignmentsForChild(
    String childId,
  ) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT qa.*, q.title, q.description, q.category, q.xp_reward,
             q.coin_reward, q.icon, q.created_at as q_created_at,
             c.name as child_name
      FROM quest_assignments qa
      JOIN quests q ON q.id = qa.quest_id
      JOIN child_profiles c ON c.id = qa.child_profile_id
      WHERE qa.child_profile_id = ?
      ORDER BY qa.updated_at DESC
    ''', [childId]);
    return rows.map(_mapDetailRow).toList();
  }

  Future<List<QuestAssignmentDetailRow>> getAssignmentsByStatus(
    String status,
  ) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT qa.*, q.title, q.description, q.category, q.xp_reward,
             q.coin_reward, q.icon, q.created_at as q_created_at,
             c.name as child_name
      FROM quest_assignments qa
      JOIN quests q ON q.id = qa.quest_id
      JOIN child_profiles c ON c.id = qa.child_profile_id
      WHERE qa.status = ?
      ORDER BY qa.updated_at DESC
    ''', [status]);
    return rows.map(_mapDetailRow).toList();
  }

  Future<List<QuestAssignmentDetailRow>> getActiveAssignmentsForParent() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT qa.*, q.title, q.description, q.category, q.xp_reward,
             q.coin_reward, q.icon, q.created_at as q_created_at,
             c.name as child_name
      FROM quest_assignments qa
      JOIN quests q ON q.id = qa.quest_id
      JOIN child_profiles c ON c.id = qa.child_profile_id
      WHERE c.is_active = 1
        AND qa.status IN ('pending', 'accepted', 'in_review', 'rejected')
      ORDER BY
        CASE qa.status
          WHEN 'in_review' THEN 0
          WHEN 'pending' THEN 1
          WHEN 'accepted' THEN 2
          WHEN 'rejected' THEN 3
          ELSE 9
        END,
        qa.updated_at DESC
      LIMIT 30
    ''');
    return rows.map(_mapDetailRow).toList();
  }

  Future<QuestAssignmentDetailRow?> getAssignmentDetail(String id) async {

    final db = await _helper.database;

    final rows = await db.rawQuery('''

      SELECT qa.*, q.title, q.description, q.category, q.xp_reward,

             q.coin_reward, q.icon, q.created_at as q_created_at,

             c.name as child_name

      FROM quest_assignments qa

      JOIN quests q ON q.id = qa.quest_id

      JOIN child_profiles c ON c.id = qa.child_profile_id

      WHERE qa.id = ?

      LIMIT 1

    ''', [id]);



    if (rows.isEmpty) return null;

    return _mapDetailRow(rows.first);

  }



  Future<void> updateAssignmentStatus(

    String id,

    String status, {

    String? reviewComment,

  }) async {

    final db = await _helper.database;

    await db.update(

      'quest_assignments',

      {

        'status': status,

        'review_comment': reviewComment,

        'updated_at': DateTime.now().toIso8601String(),

      },

      where: 'id = ?',

      whereArgs: [id],

    );

  }



  Future<void> insertEvidence(EvidenceRow evidence) async {

    final db = await _helper.database;

    await db.insert('evidences', evidence.toInsertMap());

  }



  Future<List<EvidenceRow>> getEvidences(String assignmentId) async {

    final db = await _helper.database;

    final rows = await db.query(

      'evidences',

      where: 'assignment_id = ?',

      whereArgs: [assignmentId],

      orderBy: 'created_at ASC',

    );

    return rows.map(EvidenceRow.fromMap).toList();

  }



  Future<int> countApprovedForChild(String childId) async {

    final db = await _helper.database;

    final result = await db.rawQuery(

      '''

      SELECT COUNT(*) as c FROM quest_assignments

      WHERE child_profile_id = ? AND status = 'approved'

      ''',

      [childId],

    );

    return Sqflite.firstIntValue(result) ?? 0;

  }



  Future<void> applyRewards({

    required String childId,

    required int xp,

    required int coins,

  }) async {

    final db = await _helper.database;

    final rows = await db.query(

      'child_profiles',

      where: 'id = ?',

      whereArgs: [childId],

      limit: 1,

    );

    if (rows.isEmpty) return;



    final child = ChildProfileRow.fromMap(rows.first);

    var level = child.level;

    var currentXp = child.currentXp + xp;



    while (currentXp >= level * 100) {

      currentXp -= level * 100;

      level++;

    }



    final streakUpdate = StreakHelper.compute(

      currentStreak: child.streak,

      streakShields: child.streakShields,

      streakShieldWeek: child.streakShieldWeek,

      lastActivityDate: child.lastActivityDate,

      now: DateTime.now(),

    );



    await db.update(

      'child_profiles',

      {

        'level': level,

        'current_xp': currentXp,

        'coins': child.coins + coins,

        'streak': streakUpdate.streak,

        'streak_shields': streakUpdate.streakShields,

        'streak_shield_week': streakUpdate.streakShieldWeek,

        'last_activity_date': streakUpdate.lastActivityDate,

      },

      where: 'id = ?',

      whereArgs: [childId],

    );

  }



  QuestAssignmentDetailRow _mapDetailRow(Map<String, Object?> row) {

    final quest = QuestRow(

      id: row['quest_id']! as String,

      title: row['title']! as String,

      description: row['description']! as String,

      category: row['category']! as String,

      xpReward: row['xp_reward']! as int,

      coinReward: row['coin_reward']! as int,

      icon: row['icon']! as String,

      createdAt: DateTime.parse(row['q_created_at']! as String),

    );



    final assignment = QuestAssignmentRow.fromMap(row);

    return QuestAssignmentDetailRow(
      assignment: assignment,
      quest: quest,
      childName: row['child_name']! as String,
    );
  }

  Future<List<String>> getActiveChildIds() async {
    final db = await _helper.database;
    final rows = await db.query(
      'child_profiles',
      columns: ['id'],
      where: 'is_active = 1',
    );
    return rows.map((r) => r['id']! as String).toList();
  }
}


