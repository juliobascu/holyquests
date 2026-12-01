/// Rutas nombradas de Kingdom Quest.
abstract final class AppRoutes {
  static const welcome = '/';
  static const parentHome = '/parent';
  static const createChild = '/parent/create-child';
  static const createQuest = '/parent/quests/create';
  static const parentReview = '/parent/review';
  static const parentRewards = '/parent/rewards';
  static const parentRedemptionLedger = '/parent/rewards/ledger';
  static const createReward = '/parent/rewards/create';
  static const childLogin = '/child/login';
  static const childHome = '/child/home';
  static const childQuests = '/child/quests';
  static const childRewardShop = '/child/rewards';
  static const childRedemptionLedger = '/child/rewards/ledger';
  static const childAchievements = '/child/achievements';
  static const settings = '/settings';

  static String childQuestDetail(String id) => '/child/quests/$id';
  static String submitEvidence(String id) => '/child/quests/$id/submit';
}
