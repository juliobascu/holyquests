import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/child_profile_row.dart';
import '../models/reward_rows.dart';

/// Data source SQLite para recompensas y canjes.
class RewardLocalDataSource {
  RewardLocalDataSource(this._helper);

  final DatabaseHelper _helper;

  Future<void> insertReward(RewardRow reward) async {
    final db = await _helper.database;
    await db.insert('rewards', reward.toInsertMap());
  }

  Future<List<RewardRow>> getActiveRewards() async {
    final db = await _helper.database;
    final rows = await db.query(
      'rewards',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'coin_cost ASC',
    );
    return rows.map(RewardRow.fromMap).toList();
  }

  Future<RewardRow?> getReward(String id) async {
    final db = await _helper.database;
    final rows = await db.query('rewards', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return RewardRow.fromMap(rows.first);
  }

  Future<void> deactivateReward(String id) async {
    final db = await _helper.database;
    await db.update('rewards', {'is_active': 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<RedemptionDetailRow>> getPendingRedemptions() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT rr.*, r.title, r.description, r.coin_cost, r.icon, r.is_active,
             r.created_at as r_created_at, c.name as child_name
      FROM reward_redemptions rr
      JOIN rewards r ON r.id = rr.reward_id
      JOIN child_profiles c ON c.id = rr.child_profile_id
      WHERE rr.status = 'pending'
      ORDER BY rr.requested_at ASC
    ''');
    return rows.map(_mapRedemptionDetail).toList();
  }

  Future<List<RedemptionDetailRow>> getAllRedemptions() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT rr.*, r.title, r.description, r.coin_cost, r.icon, r.is_active,
             r.created_at as r_created_at, c.name as child_name
      FROM reward_redemptions rr
      JOIN rewards r ON r.id = rr.reward_id
      JOIN child_profiles c ON c.id = rr.child_profile_id
      ORDER BY
        CASE rr.status WHEN 'pending' THEN 0 ELSE 1 END,
        rr.requested_at DESC
    ''');
    return rows.map(_mapRedemptionDetail).toList();
  }

  Future<List<RedemptionDetailRow>> getRedemptionsForChild(String childId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT rr.*, r.title, r.description, r.coin_cost, r.icon, r.is_active,
             r.created_at as r_created_at, c.name as child_name
      FROM reward_redemptions rr
      JOIN rewards r ON r.id = rr.reward_id
      JOIN child_profiles c ON c.id = rr.child_profile_id
      WHERE rr.child_profile_id = ?
      ORDER BY rr.requested_at DESC
    ''', [childId]);
    return rows.map(_mapRedemptionDetail).toList();
  }

  /// Canje atómico: resta monedas y crea solicitud pending.
  Future<void> redeemReward({
    required RewardRedemptionRow redemption,
    required int coinCost,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final childRows = await txn.query(
        'child_profiles',
        where: 'id = ?',
        whereArgs: [redemption.childProfileId],
        limit: 1,
      );
      if (childRows.isEmpty) throw StateError('CHILD_NOT_FOUND');

      final child = ChildProfileRow.fromMap(childRows.first);
      if (child.coins < coinCost) throw StateError('INSUFFICIENT_COINS');

      await txn.update(
        'child_profiles',
        {'coins': child.coins - coinCost},
        where: 'id = ?',
        whereArgs: [child.id],
      );
      await txn.insert('reward_redemptions', {
        'id': redemption.id,
        'reward_id': redemption.rewardId,
        'child_profile_id': redemption.childProfileId,
        'status': redemption.status,
        'requested_at': redemption.requestedAt.toIso8601String(),
        'resolved_at': null,
      });
    });
  }

  Future<String?> getRedemptionChildId(String redemptionId) async {
    final db = await _helper.database;
    final rows = await db.query(
      'reward_redemptions',
      columns: ['child_profile_id'],
      where: 'id = ?',
      whereArgs: [redemptionId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['child_profile_id'] as String;
  }

  Future<void> fulfillRedemption(String redemptionId) async {
    final db = await _helper.database;
    await db.update(
      'reward_redemptions',
      {
        'status': 'fulfilled',
        'resolved_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [redemptionId],
    );
  }

  /// Cancela canje y devuelve monedas al hijo.
  Future<void> cancelRedemption(String redemptionId) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.rawQuery('''
        SELECT rr.*, r.coin_cost
        FROM reward_redemptions rr
        JOIN rewards r ON r.id = rr.reward_id
        WHERE rr.id = ?
        LIMIT 1
      ''', [redemptionId]);
      if (rows.isEmpty) return;

      final childId = rows.first['child_profile_id']! as String;
      final coinCost = rows.first['coin_cost']! as int;
      final status = rows.first['status']! as String;
      if (status != 'pending') return;

      final childRows = await txn.query(
        'child_profiles',
        where: 'id = ?',
        whereArgs: [childId],
        limit: 1,
      );
      if (childRows.isEmpty) return;

      final coins = childRows.first['coins']! as int;
      await txn.update(
        'child_profiles',
        {'coins': coins + coinCost},
        where: 'id = ?',
        whereArgs: [childId],
      );
      await txn.update(
        'reward_redemptions',
        {
          'status': 'cancelled',
          'resolved_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [redemptionId],
      );
    });
  }

  RedemptionDetailRow _mapRedemptionDetail(Map<String, Object?> row) {
    final reward = RewardRow(
      id: row['reward_id']! as String,
      title: row['title']! as String,
      description: row['description']! as String,
      coinCost: row['coin_cost']! as int,
      icon: row['icon']! as String,
      isActive: (row['is_active']! as int) == 1,
      createdAt: DateTime.parse(row['r_created_at']! as String),
    );
    final redemption = RewardRedemptionRow.fromMap(row);
    return RedemptionDetailRow(
      redemption: redemption,
      reward: reward,
      childName: row['child_name']! as String,
    );
  }
}
