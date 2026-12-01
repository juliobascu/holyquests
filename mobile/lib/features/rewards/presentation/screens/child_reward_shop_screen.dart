import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:kingdom_quest/core/effects/kingdom_celebration.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';



import '../../../../app/router/app_routes.dart';

import '../../../../core/widgets/rpg_button.dart';

import '../../../../core/widgets/rpg_card.dart';

import '../../../../core/widgets/rpg_scaffold.dart';

import '../../../family/presentation/providers/family_providers.dart';

import '../../../quests/presentation/providers/quest_providers.dart';

import '../providers/reward_providers.dart';

import '../widgets/reward_card.dart';



/// Tienda del reino — el hijo canjea monedas por recompensas.

class ChildRewardShopScreen extends ConsumerWidget {

  const ChildRewardShopScreen({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final l10n = AppLocalizations.of(context)!;

    final session = ref.watch(activeChildSessionProvider);

    if (session == null) {

      WidgetsBinding.instance.addPostFrameCallback((_) {

        if (context.mounted) context.go(AppRoutes.childLogin);

      });

      return const SizedBox.shrink();

    }



    final childAsync = ref.watch(activeChildProfileProvider);

    final rewardsAsync = ref.watch(activeRewardsProvider);

    final historyAsync = ref.watch(childRedemptionsProvider(session.id));

    final pendingCount = historyAsync.valueOrNull

            ?.where((r) => r.isPending)

            .length ??

        0;



    return RpgScaffold(

      appBar: RpgAppBar(

        title: l10n.rewardShop,

        leading: IconButton(

          icon: const Icon(Icons.arrow_back),

          onPressed: () => context.go(AppRoutes.childHome),

        ),

        actions: [

          IconButton(

            icon: Badge(

              isLabelVisible: pendingCount > 0,

              label: Text('$pendingCount'),

              child: const Icon(Icons.receipt_long),

            ),

            tooltip: l10n.openRedemptionLedger,

            onPressed: () => context.push(AppRoutes.childRedemptionLedger),

          ),

        ],

      ),

      body: Padding(

        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            childAsync.when(

              loading: () => const SizedBox.shrink(),

              error: (_, __) => const SizedBox.shrink(),

              data: (child) {

                if (child == null) return const SizedBox.shrink();

                return RpgCard(

                  child: Row(

                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [

                      Text('🪙', style: Theme.of(context).textTheme.headlineMedium),

                      const SizedBox(width: 8),

                      Text(

                        '${child.coins} ${l10n.coins}',

                        style: Theme.of(context).textTheme.titleLarge,

                      ),

                    ],

                  ),

                );

              },

            ),

            const SizedBox(height: 12),

            RpgButton(

              label: l10n.openRedemptionLedger,

              icon: Icons.receipt_long,

              isSecondary: true,

              onPressed: () => context.push(AppRoutes.childRedemptionLedger),

            ),

            const SizedBox(height: 16),

            Text(l10n.availableRewards, style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 8),

            Expanded(

              child: rewardsAsync.when(

                loading: () => const Center(child: CircularProgressIndicator()),

                error: (_, __) => Center(child: Text(l10n.errorGeneric)),

                data: (rewards) {

                  if (rewards.isEmpty) {

                    return Center(

                      child: Text(l10n.noRewardsYet, textAlign: TextAlign.center),

                    );

                  }

                  return ListView.separated(

                    itemCount: rewards.length,

                    separatorBuilder: (_, __) => const SizedBox(height: 10),

                    itemBuilder: (context, index) {

                      final reward = rewards[index];

                      final child = childAsync.valueOrNull;

                      final canAfford =

                          child != null && child.coins >= reward.coinCost;



                      return RewardCard(

                        reward: reward,

                        onTap: canAfford

                            ? () => _redeem(

                                  context,

                                  ref,

                                  reward.id,

                                  session.id,

                                  l10n,

                                )

                            : () {

                                ScaffoldMessenger.of(context).showSnackBar(

                                  SnackBar(content: Text(l10n.notEnoughCoins)),

                                );

                              },

                      );

                    },

                  );

                },

              ),

            ),

          ],

        ),

      ),

    );

  }



  Future<void> _redeem(

    BuildContext context,

    WidgetRef ref,

    String rewardId,

    String childId,

    AppLocalizations l10n,

  ) async {

    try {

      await ref.read(rewardRepositoryProvider).redeemReward(

            rewardId: rewardId,

            childProfileId: childId,

          );

      refreshData(ref);

      if (context.mounted) {
        await KingdomCelebration.show(
          context,
          title: l10n.redemptionRequestedCelebration,
          subtitle: l10n.redemptionRequestedCelebrationHint,
          kind: KingdomCelebrationKind.redemptionRequested,
        );
      }

    } catch (e) {

      if (context.mounted) {

        final msg = e.toString().contains('INSUFFICIENT')

            ? l10n.notEnoughCoins

            : l10n.errorGeneric;

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

      }

    }

  }

}


