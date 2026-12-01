import 'package:kingdom_quest/core/constants/achievement_definitions.dart';

import 'package:kingdom_quest/database/datasources/achievement_local_datasource.dart';

import 'package:kingdom_quest/database/datasources/child_profile_local_datasource.dart';

import 'package:kingdom_quest/database/datasources/quest_local_datasource.dart';



/// Evalúa y desbloquea logros tras eventos del juego.

class AchievementService {

  AchievementService({

    required AchievementLocalDataSource achievementDataSource,

    required QuestLocalDataSource questDataSource,

    required ChildProfileLocalDataSource childDataSource,

  })  : _achievements = achievementDataSource,

        _quests = questDataSource,

        _children = childDataSource;



  final AchievementLocalDataSource _achievements;

  final QuestLocalDataSource _quests;

  final ChildProfileLocalDataSource _children;



  Future<List<String>> afterQuestApproved(String childId) async {

    final unlocked = <String>[];

    final child = await _children.getById(childId);

    if (child == null) return unlocked;



    final approved = await _quests.countApprovedForChild(childId);

    unlocked.addAll(await _tryUnlock(childId, [

      if (approved >= 1) 'first_quest',

      if (approved >= 5) 'quests_5',

      if (approved >= 10) 'quests_10',

      if (child.streak >= 3) 'streak_3',

      if (child.streak >= 7) 'streak_7',

    ]));

    return unlocked;

  }



  Future<List<String>> afterEvidenceSubmitted(String childId) async {

    return _tryUnlock(childId, ['first_file']);

  }



  Future<List<String>> afterRedemptionFulfilled(String childId) async {

    final count = await _achievements.countFulfilledRedemptions(childId);

    if (count < 1) return [];

    return _tryUnlock(childId, ['first_redeem']);

  }



  Future<List<String>> _tryUnlock(

    String childId,

    List<String> codes,

  ) async {

    final unlocked = <String>[];

    for (final code in codes) {

      if (AchievementDefinitions.byCode(code) == null) continue;

      final result = await _achievements.unlockIfNew(childId, code);

      if (result != null) unlocked.add(result);

    }

    return unlocked;

  }

}


