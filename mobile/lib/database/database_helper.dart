import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// Acceso SQLite local para Kingdom Quest MVP.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;
  static const _dbVersion = 5;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = kIsWeb
        ? 'kingdom_quest.db'
        : p.join(await getDatabasesPath(), 'kingdom_quest.db');

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createBaseTables(db);
    if (version >= 2) await _createQuestTables(db);
    if (version >= 3) await _createRewardTables(db);
    if (version >= 4) await _createAchievementTables(db);
    if (version >= 5) await _createRecurringQuestTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createQuestTables(db);
    if (oldVersion < 3) await _createRewardTables(db);
    if (oldVersion < 4) await _upgradeToV4(db);
    if (oldVersion < 5) await _upgradeToV5(db);
  }

  Future<void> _upgradeToV4(Database db) async {
    await db.execute('ALTER TABLE evidences ADD COLUMN file_name TEXT');
    await db.execute('ALTER TABLE evidences ADD COLUMN mime_type TEXT');
    await db.execute(
      'ALTER TABLE child_profiles ADD COLUMN last_activity_date TEXT',
    );
    await db.execute(
      'ALTER TABLE child_profiles ADD COLUMN streak_shields INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      'ALTER TABLE child_profiles ADD COLUMN streak_shield_week TEXT',
    );
    await _createAchievementTables(db);
  }

  Future<void> _upgradeToV5(Database db) async {
    await _createRecurringQuestTables(db);
    await db.execute(
      'ALTER TABLE quest_assignments ADD COLUMN recurring_quest_id TEXT',
    );
    await db.execute(
      'ALTER TABLE quest_assignments ADD COLUMN scheduled_date TEXT',
    );
  }

  Future<void> _createBaseTables(Database db) async {
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE child_profiles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        pin_hash TEXT NOT NULL,
        avatar_emoji TEXT NOT NULL DEFAULT '🛡️',
        level INTEGER NOT NULL DEFAULT 1,
        current_xp INTEGER NOT NULL DEFAULT 0,
        coins INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 0,
        last_activity_date TEXT,
        streak_shields INTEGER NOT NULL DEFAULT 1,
        streak_shield_week TEXT,
        created_at TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.insert('app_settings', {
      'key': AppConstants.settingsKeyLocale,
      'value': AppConstants.defaultLocale,
    });
  }

  Future<void> _createQuestTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS quests (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        xp_reward INTEGER NOT NULL,
        coin_reward INTEGER NOT NULL,
        icon TEXT NOT NULL DEFAULT '📜',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quest_assignments (
        id TEXT PRIMARY KEY,
        quest_id TEXT NOT NULL,
        child_profile_id TEXT NOT NULL,
        status TEXT NOT NULL,
        review_comment TEXT,
        assigned_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        recurring_quest_id TEXT,
        scheduled_date TEXT,
        FOREIGN KEY (quest_id) REFERENCES quests(id),
        FOREIGN KEY (child_profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS evidences (
        id TEXT PRIMARY KEY,
        assignment_id TEXT NOT NULL,
        type TEXT NOT NULL,
        text_content TEXT,
        photo_base64 TEXT,
        file_name TEXT,
        mime_type TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (assignment_id) REFERENCES quest_assignments(id)
      )
    ''');
  }

  Future<void> _createRecurringQuestTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recurring_quests (
        id TEXT PRIMARY KEY,
        child_profile_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        xp_reward INTEGER NOT NULL,
        coin_reward INTEGER NOT NULL,
        icon TEXT NOT NULL DEFAULT '📜',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (child_profile_id) REFERENCES child_profiles(id)
      )
    ''');
  }

  Future<void> _createRewardTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS rewards (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        coin_cost INTEGER NOT NULL,
        icon TEXT NOT NULL DEFAULT '🎁',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS reward_redemptions (
        id TEXT PRIMARY KEY,
        reward_id TEXT NOT NULL,
        child_profile_id TEXT NOT NULL,
        status TEXT NOT NULL,
        requested_at TEXT NOT NULL,
        resolved_at TEXT,
        FOREIGN KEY (reward_id) REFERENCES rewards(id),
        FOREIGN KEY (child_profile_id) REFERENCES child_profiles(id)
      )
    ''');
  }

  Future<void> _createAchievementTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS achievement_unlocks (
        id TEXT PRIMARY KEY,
        child_profile_id TEXT NOT NULL,
        achievement_code TEXT NOT NULL,
        unlocked_at TEXT NOT NULL,
        UNIQUE(child_profile_id, achievement_code),
        FOREIGN KEY (child_profile_id) REFERENCES child_profiles(id)
      )
    ''');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
