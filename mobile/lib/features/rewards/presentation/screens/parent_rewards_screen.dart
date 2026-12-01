import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/effects/kingdom_celebration.dart';
import 'package:kingdom_quest/l10n/achievement_l10n.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_card.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../quests/presentation/providers/quest_providers.dart';
import '../providers/reward_providers.dart';
import '../widgets/reward_card.dart';

/// Panel padre: catálogo de recompensas + canjes pendientes.
class ParentRewardsScreen extends ConsumerWidget {
  const ParentRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rewardsAsync = ref.watch(activeRewardsProvider);
    final pendingAsync = ref.watch(pendingRedemptionsProvider);

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.rewardsCatalog,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: l10n.openRedemptionLedger,
            onPressed: () => context.push(AppRoutes.parentRedemptionLedger),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoutes.createReward),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createReward),
        backgroundColor: Color(AppColors.gold),
        foregroundColor: Color(AppColors.backgroundDark),
        icon: const Icon(Icons.add),
        label: Text(l10n.createRewardButton),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pendingRedemptions, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.parentRedemptionLedger),
              icon: const Icon(Icons.receipt_long),
              label: Text(l10n.openRedemptionLedger),
            ),
            const SizedBox(height: 8),
            pendingAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => Text(l10n.errorGeneric),
              data: (items) {
                if (items.isEmpty) {
                  return Text(l10n.noPendingRedemptions, style: Theme.of(context).textTheme.bodyMedium);
                }
                return Column(
                  children: items.map((r) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: RpgCard(
                        child: Row(
                          children: [
                            Text(r.rewardIcon, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${r.childName} — ${r.rewardTitle}',
                                      style: Theme.of(context).textTheme.titleMedium),
                                  Text('${r.coinCost} 🪙', style: Theme.of(context).textTheme.bodyMedium),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Color(AppColors.success)),
                              onPressed: () async {
                                final unlocked = await ref
                                    .read(rewardRepositoryProvider)
                                    .fulfillRedemption(r.id);
                                refreshData(ref);
                                if (!context.mounted) return;
                                await KingdomCelebration.show(
                                  context,
                                  title: l10n.redemptionFulfilledCelebration,
                                  subtitle: '${r.childName} · ${r.rewardTitle}',
                                  kind: KingdomCelebrationKind.redemptionFulfilled,
                                );
                                if (unlocked.isNotEmpty && context.mounted) {
                                  await KingdomCelebration.show(
                                    context,
                                    title: l10n.achievementUnlockedCelebration,
                                    subtitle: l10n.achievementTitle(unlocked.first),
                                    kind: KingdomCelebrationKind.achievementUnlock,
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Color(AppColors.error)),
                              onPressed: () async {
                                await ref.read(rewardRepositoryProvider).cancelRedemption(r.id);
                                refreshData(ref);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(l10n.rewardsCatalog, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Expanded(
              child: rewardsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(child: Text(l10n.errorGeneric)),
                data: (rewards) {
                  if (rewards.isEmpty) {
                    return Center(child: Text(l10n.noRewardsYet, textAlign: TextAlign.center));
                  }
                  return ListView.separated(
                    itemCount: rewards.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final reward = rewards[index];
                      return RewardCard(
                        reward: reward,
                        onTap: () {},
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Color(AppColors.error)),
                          onPressed: () async {
                            await ref.read(rewardRepositoryProvider).deactivateReward(reward.id);
                            refreshData(ref);
                          },
                        ),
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
}
