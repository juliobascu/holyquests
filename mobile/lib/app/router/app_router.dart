import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/features/achievements/presentation/screens/child_achievements_screen.dart';
import 'package:kingdom_quest/features/family/presentation/screens/child_home_screen.dart';
import 'package:kingdom_quest/features/family/presentation/screens/child_login_screen.dart';
import 'package:kingdom_quest/features/family/presentation/screens/create_child_screen.dart';
import 'package:kingdom_quest/features/family/presentation/screens/parent_home_screen.dart';
import 'package:kingdom_quest/features/onboarding/presentation/role_selection_screen.dart';
import 'package:kingdom_quest/features/quests/presentation/screens/child_quest_detail_screen.dart';
import 'package:kingdom_quest/features/quests/presentation/screens/child_quests_screen.dart';
import 'package:kingdom_quest/features/quests/presentation/screens/create_quest_screen.dart';
import 'package:kingdom_quest/features/quests/presentation/screens/parent_review_screen.dart';
import 'package:kingdom_quest/features/quests/presentation/screens/submit_evidence_screen.dart';
import 'package:kingdom_quest/features/rewards/presentation/screens/child_reward_shop_screen.dart';
import 'package:kingdom_quest/features/rewards/presentation/screens/redemption_ledger_screen.dart';
import 'package:kingdom_quest/features/rewards/presentation/screens/create_reward_screen.dart';
import 'package:kingdom_quest/features/rewards/presentation/screens/parent_rewards_screen.dart';
import 'package:kingdom_quest/features/settings/presentation/settings_screen.dart';

import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentHome,
        builder: (context, state) => const ParentHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.createChild,
        builder: (context, state) => const CreateChildScreen(),
      ),
      GoRoute(
        path: AppRoutes.createQuest,
        builder: (context, state) => const CreateQuestScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentReview,
        builder: (context, state) => const ParentReviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.parentRewards,
        builder: (context, state) => const ParentRewardsScreen(),
        routes: [
          GoRoute(
            path: 'ledger',
            builder: (context, state) => const RedemptionLedgerScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.createReward,
        builder: (context, state) => const CreateRewardScreen(),
      ),
      GoRoute(
        path: AppRoutes.childLogin,
        builder: (context, state) => const ChildLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.childHome,
        builder: (context, state) => const ChildHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.childQuests,
        builder: (context, state) => const ChildQuestsScreen(),
        routes: [
          GoRoute(
            path: ':assignmentId',
            builder: (context, state) => ChildQuestDetailScreen(
              assignmentId: state.pathParameters['assignmentId']!,
            ),
            routes: [
              GoRoute(
                path: 'submit',
                builder: (context, state) => SubmitEvidenceScreen(
                  assignmentId: state.pathParameters['assignmentId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.childRewardShop,
        builder: (context, state) => const ChildRewardShopScreen(),
        routes: [
          GoRoute(
            path: 'ledger',
            builder: (context, state) => const ChildRedemptionLedgerScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.childAchievements,
        builder: (context, state) => const ChildAchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );
});
