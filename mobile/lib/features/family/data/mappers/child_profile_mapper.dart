import 'package:kingdom_quest/database/models/child_profile_row.dart';

import '../../domain/entities/child_profile_entity.dart';

/// Mapea filas SQLite a entidades de dominio.
class ChildProfileMapper {
  const ChildProfileMapper._();

  static ChildProfileEntity toEntity(ChildProfileRow row) {
    return ChildProfileEntity(
      id: row.id,
      name: row.name,
      avatarEmoji: row.avatarEmoji,
      level: row.level,
      currentXp: row.currentXp,
      coins: row.coins,
      streak: row.streak,
      streakShields: row.streakShields,
      createdAt: row.createdAt,
    );
  }

  static List<ChildProfileEntity> toEntityList(List<ChildProfileRow> rows) {
    return rows.map(toEntity).toList();
  }
}
