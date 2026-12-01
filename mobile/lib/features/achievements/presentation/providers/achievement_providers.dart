import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kingdom_quest/database/datasources/achievement_local_datasource.dart';

import 'package:kingdom_quest/database/datasources/child_profile_local_datasource.dart';

import 'package:kingdom_quest/database/datasources/quest_local_datasource.dart';

import 'package:kingdom_quest/features/achievements/data/repositories/achievement_repository_impl.dart';

import 'package:kingdom_quest/features/achievements/domain/entities/achievement_entity.dart';

import 'package:kingdom_quest/features/achievements/domain/services/achievement_service.dart';

import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';

import 'package:kingdom_quest/features/quests/presentation/providers/quest_providers.dart';



final achievementLocalDataSourceProvider =

    Provider<AchievementLocalDataSource>((ref) {

  return AchievementLocalDataSource(ref.watch(databaseHelperProvider));

});



final achievementRepositoryProvider = Provider<AchievementRepositoryImpl>((ref) {

  return AchievementRepositoryImpl(ref.watch(achievementLocalDataSourceProvider));

});



final achievementServiceProvider = Provider<AchievementService>((ref) {

  return AchievementService(

    achievementDataSource: ref.watch(achievementLocalDataSourceProvider),

    questDataSource: ref.watch(questLocalDataSourceProvider),

    childDataSource: ref.watch(childProfileLocalDataSourceProvider),

  );

});



final childAchievementsProvider =

    FutureProvider.family<List<AchievementEntity>, String>((ref, childId) async {

  ref.watch(dataRefreshProvider);

  return ref.read(achievementRepositoryProvider).getForChild(childId);

});


