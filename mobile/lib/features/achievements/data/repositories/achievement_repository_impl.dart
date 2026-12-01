import 'package:kingdom_quest/core/constants/achievement_definitions.dart';
import 'package:kingdom_quest/database/datasources/achievement_local_datasource.dart';
import 'package:kingdom_quest/features/achievements/domain/entities/achievement_entity.dart';

/// Repositorio de logros del reino.
class AchievementRepositoryImpl {
  AchievementRepositoryImpl(this._dataSource);

  final AchievementLocalDataSource _dataSource;

  Future<List<AchievementEntity>> getForChild(String childId) async {
    final unlocked = await _dataSource.getUnlockedCodes(childId);
    return AchievementDefinitions.all
        .map(
          (def) => AchievementEntity.fromDefinition(
            definition: def,
            isUnlocked: unlocked.contains(def.code),
          ),
        )
        .toList();
  }
}


