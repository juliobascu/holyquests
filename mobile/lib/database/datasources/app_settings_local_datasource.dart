import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';

/// Data source para ajustes de la app (idioma, etc.).
class AppSettingsLocalDataSource {
  AppSettingsLocalDataSource(this._helper);

  final DatabaseHelper _helper;

  Future<String?> getValue(String key) async {
    final db = await _helper.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setValue(String key, String value) async {
    final db = await _helper.database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
