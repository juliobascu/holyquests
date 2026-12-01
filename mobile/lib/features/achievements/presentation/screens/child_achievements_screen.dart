import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/achievement_definitions.dart';
import 'package:kingdom_quest/features/achievements/domain/entities/achievement_entity.dart';
import 'package:kingdom_quest/features/achievements/presentation/providers/achievement_providers.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';
import 'package:kingdom_quest/l10n/achievement_l10n.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../core/widgets/rpg_card.dart';
import '../../../../core/widgets/rpg_scaffold.dart';

/// Galería de logros del héroe.
class ChildAchievementsScreen extends ConsumerWidget {
  const ChildAchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(activeChildSessionProvider);
    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
      return const SizedBox.shrink();
    }

    final achievementsAsync =
        ref.watch(childAchievementsProvider(session.id));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.achievementsTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: achievementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (items) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l10n.achievementsSubtitle,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            ...items.map(
              (a) => _AchievementTile(achievement: a, l10n: l10n),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement, required this.l10n});

  final AchievementEntity achievement;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final def = AchievementDefinitions.byCode(achievement.code);
    final icon = def?.icon ?? '🏅';
    final unlocked = achievement.isUnlocked;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RpgCard(
        child: Row(
          children: [
            Text(
              icon,
              style: TextStyle(
                fontSize: 36,
                color: unlocked ? null : Colors.grey,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.achievementTitle(achievement.code),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: unlocked
                              ? const Color(AppColors.gold)
                              : Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.achievementDescription(achievement.code),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(
              unlocked ? Icons.check_circle : Icons.lock_outline,
              color: unlocked
                  ? const Color(AppColors.gold)
                  : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
