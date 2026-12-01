import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/effects/kingdom_celebration.dart';
import 'package:kingdom_quest/l10n/achievement_l10n.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../quests/presentation/providers/quest_providers.dart';
import '../providers/reward_providers.dart';
import '../../domain/entities/reward_entity.dart';
import '../widgets/redemption_ledger_tile.dart';

/// Registro completo de canjes — padre (todos) o hijo (propios).
class RedemptionLedgerScreen extends ConsumerWidget {
  const RedemptionLedgerScreen({super.key, this.childId});

  /// Si es null, muestra todos los canjes (vista padre).
  final String? childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isParent = childId == null;
    final ledgerAsync = isParent
        ? ref.watch(allRedemptionsProvider)
        : ref.watch(childRedemptionsProvider(childId!));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.redemptionLedger,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isParent ? l10n.redemptionLedgerParentHint : l10n.redemptionLedgerChildHint,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ledgerAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(child: Text(l10n.errorGeneric)),
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noRedemptionsYet,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final pending = items.where((r) => r.isPending).length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pending > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${l10n.pendingRedemptions}: $pending',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      Expanded(
                        child: ListView(
                          children: items.map((r) {
                            return RedemptionLedgerTile(
                              redemption: r,
                              l10n: l10n,
                              showChildName: isParent,
                              onFulfill: isParent && r.isPending
                                  ? () => _fulfill(context, ref, r)
                                  : null,
                              onCancel: isParent && r.isPending
                                  ? () => _cancel(ref, r.id)
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fulfill(
    BuildContext context,
    WidgetRef ref,
    RedemptionEntity r,
  ) async {
    final repo = ref.read(rewardRepositoryProvider);
    final l10n = AppLocalizations.of(context)!;
    final unlocked = await repo.fulfillRedemption(r.id);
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
  }

  Future<void> _cancel(WidgetRef ref, String id) async {
    await ref.read(rewardRepositoryProvider).cancelRedemption(id);
    refreshData(ref);
  }
}

/// Registro del hijo activo en sesión.
class ChildRedemptionLedgerScreen extends ConsumerWidget {
  const ChildRedemptionLedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(activeChildSessionProvider);
    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
      return const SizedBox.shrink();
    }
    return RedemptionLedgerScreen(childId: session.id);
  }
}
