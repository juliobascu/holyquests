import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/effects/rpg_entrance.dart';
import '../../../../core/widgets/fantasy_background.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../quests/presentation/widgets/guild_quest_board.dart';
import '../../../quests/presentation/widgets/hero_journal_hud.dart';
import '../providers/family_providers.dart';
import '../../../quests/presentation/providers/quest_providers.dart';

/// Dashboard del héroe — Diario del héroe + tablero del gremio.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(activeChildSessionProvider);
    final locale = Localizations.localeOf(context).languageCode;

    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.childLogin);
      });
      return const SizedBox.shrink();
    }

    final childAsync = ref.watch(activeChildProfileProvider);
    final boardAsync = ref.watch(childGuildBoardProvider(session.id));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.heroJournalTitle,
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront),
            tooltip: l10n.rewardShop,
            onPressed: () => context.push(AppRoutes.childRewardShop),
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events),
            tooltip: l10n.myAchievements,
            onPressed: () => context.push(AppRoutes.childAchievements),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(activeChildSessionProvider.notifier).state = null;
              context.go(AppRoutes.welcome);
            },
          ),
        ],
      ),
      body: FantasyBackground(
        child: childAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (child) {
            if (child == null) return Center(child: Text(l10n.errorGeneric));

            return RefreshIndicator(
              onRefresh: () async => refreshData(ref),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  children: [
                    RpgEntrance(
                      child: HeroJournalHud(
                        child: child,
                        l10n: l10n,
                        locale: locale,
                      ),
                    ),
                    const SizedBox(height: 20),
                    RpgEntrance(
                      delayMs: 100,
                      child: boardAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                      error: (_, __) => Text(l10n.errorGeneric),
                      data: (quests) =>
                          GuildQuestBoard(quests: quests, l10n: l10n),
                      ),
                    ),
                    const SizedBox(height: 16),
                    RpgEntrance(
                      delayMs: 180,
                      child: _QuickActions(l10n: l10n),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.receipt_long,
            label: l10n.openRedemptionLedger,
            onTap: () => context.push(AppRoutes.childRedemptionLedger),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickTile(
            icon: Icons.history,
            label: l10n.questHistory,
            onTap: () => context.push(AppRoutes.childQuests),
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(AppColors.surface).withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: const Color(AppColors.gold)),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
