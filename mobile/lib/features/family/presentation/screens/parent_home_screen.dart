import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../quests/presentation/providers/quest_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../providers/family_providers.dart';
import '../widgets/parent_active_quests_section.dart';
import '../widgets/parent_daily_quests_section.dart';
import '../widgets/parent_hero_card.dart';
import '../widgets/parent_quick_actions.dart';
import '../widgets/parent_realm_panel.dart';

/// Salón Real del padre — panel mockup con héroes, diarias y misiones activas.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final childrenAsync = ref.watch(activeChildrenProvider);
    final reviewsAsync = ref.watch(pendingReviewsProvider);
    final redemptionsAsync = ref.watch(pendingRedemptionsProvider);
    final activeQuestsAsync = ref.watch(parentActiveQuestsProvider);

    final reviewCount =
        reviewsAsync.maybeWhen(data: (r) => r.length, orElse: () => 0);
    final redeemCount =
        redemptionsAsync.maybeWhen(data: (r) => r.length, orElse: () => 0);

    return RpgScaffold(
      useParentBackground: true,
      appBar: RpgAppBar(
        title: l10n.parentDashboard,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => refreshData(ref),
        child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.parentDashboardSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(AppColors.textSecondary),
                      ),
                ),
                const SizedBox(height: 16),
                ParentQuickActions(
                  l10n: l10n,
                  pendingReviews: reviewCount,
                  pendingRedemptions: redeemCount,
                  onReview: () => context.push(AppRoutes.parentReview),
                  onRewards: () => context.push(AppRoutes.parentRewards),
                  onCreateQuest: () => context.push(AppRoutes.createQuest),
                  onCreateReward: () => context.push(AppRoutes.createReward),
                  onLedger: () => context.push(AppRoutes.parentRedemptionLedger),
                ),
                const SizedBox(height: 20),
                childrenAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => Center(child: Text(l10n.errorGeneric)),
                  data: (children) {
                    if (children.isEmpty) {
                      return _EmptyChildren(
                        onCreate: () => context.push(AppRoutes.createChild),
                      );
                    }

                    return ParentRealmPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(label: l10n.myChildren),
                          const SizedBox(height: 10),
                          ...children.map((c) => ParentHeroCard(profile: c)),
                          const SizedBox(height: 18),
                          _SectionTitle(label: l10n.parentManageDailyQuests),
                          const SizedBox(height: 8),
                          ParentDailyQuestsSection(l10n: l10n),
                          const SizedBox(height: 18),
                          _SectionTitle(label: l10n.parentActiveQuestsTitle),
                          const SizedBox(height: 8),
                          activeQuestsAsync.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            error: (_, __) => Text(l10n.errorGeneric),
                            data: (quests) => ParentActiveQuestsSection(
                              quests: quests,
                              l10n: l10n,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: const Color(AppColors.goldLight),
            letterSpacing: 1.4,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _EmptyChildren extends StatelessWidget {
  const _EmptyChildren({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ParentRealmPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏰', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(l10n.noChildrenYet, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(l10n.noChildrenHint, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          RpgButton(
            label: l10n.createFirstChild,
            icon: Icons.person_add_alt_1,
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}
