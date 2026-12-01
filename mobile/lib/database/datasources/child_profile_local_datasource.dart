import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/child_profile_row.dart';

/// Data source local para perfiles de hijo.
class ChildProfileLocalDataSource {
  ChildProfileLocalDataSource(this._helper);

  final DatabaseHelper _helper;

  Future<List<ChildProfileRow>> getActiveProfiles() async {
    final db = await _helper.database;
    final rows = await db.query(
      'child_profiles',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
    return rows.map(ChildProfileRow.fromMap).toList();
  }

  Stream<List<ChildProfileRow>> watchActiveProfiles() async* {
    yield await getActiveProfiles();
    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      yield await getActiveProfiles();
    }
  }

  Future<ChildProfileRow?> getById(String id) async {
    final db = await _helper.database;
    final rows = await db.query(
      'child_profiles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ChildProfileRow.fromMap(rows.first);
  }

  Future<int> countActive() async {
    final db = await _helper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as c FROM child_profiles WHERE is_active = 1',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> insert(ChildProfileRow profile) async {
    final db = await _helper.database;
    await db.insert('child_profiles', profile.toInsertMap());
  }

  Future<void> deactivate(String id) async {
    final db = await _helper.database;
    await db.update(
      'child_profiles',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
