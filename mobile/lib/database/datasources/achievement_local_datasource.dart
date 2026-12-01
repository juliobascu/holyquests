import 'package:sqflite/sqflite.dart';

import 'package:uuid/uuid.dart';



import '../database_helper.dart';



/// Desbloqueos de logros por hijo.

class AchievementLocalDataSource {

  AchievementLocalDataSource(this._helper);



  final DatabaseHelper _helper;

  static const _uuid = Uuid();



  Future<List<String>> getUnlockedCodes(String childId) async {

    final db = await _helper.database;

    final rows = await db.query(

      'achievement_unlocks',

      columns: ['achievement_code'],

      where: 'child_profile_id = ?',

      whereArgs: [childId],

      orderBy: 'unlocked_at ASC',

    );

    return rows.map((r) => r['achievement_code']! as String).toList();

  }



  Future<bool> isUnlocked(String childId, String code) async {

    final db = await _helper.database;

    final rows = await db.query(

      'achievement_unlocks',

      where: 'child_profile_id = ? AND achievement_code = ?',

      whereArgs: [childId, code],

      limit: 1,

    );

    return rows.isNotEmpty;

  }



  Future<String?> unlockIfNew(String childId, String code) async {

    if (await isUnlocked(childId, code)) return null;

    final id = _uuid.v4();

    final db = await _helper.database;

    await db.insert('achievement_unlocks', {

      'id': id,

      'child_profile_id': childId,

      'achievement_code': code,

      'unlocked_at': DateTime.now().toIso8601String(),

    });

    return code;

  }



  Future<int> countFulfilledRedemptions(String childId) async {

    final db = await _helper.database;

    final result = await db.rawQuery(

      '''

      SELECT COUNT(*) as c FROM reward_redemptions

      WHERE child_profile_id = ? AND status = 'fulfilled'

      ''',

      [childId],

    );

    return Sqflite.firstIntValue(result) ?? 0;

  }

}


