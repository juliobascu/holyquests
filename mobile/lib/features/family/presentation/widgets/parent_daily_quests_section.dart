import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/features/quests/domain/entities/recurring_quest_entity.dart';
import 'package:kingdom_quest/features/quests/presentation/providers/quest_providers.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Gestión de misiones diarias recurrentes (activar / pausar).
class ParentDailyQuestsSection extends ConsumerWidget {
  const ParentDailyQuestsSection({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(parentRecurringQuestsProvider);

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, __) => Text(l10n.errorGeneric),
      data: (items) {
        if (items.isEmpty) return Text(l10n.parentNoDailyQuests);
        return Column(
          children: items.map((q) => _DailyRow(item: q, l10n: l10n)).toList(),
        );
      },
    );
  }
}

class _DailyRow extends ConsumerWidget {
  const _DailyRow({required this.item, required this.l10n});

  final RecurringQuestEntity item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = SkinScope.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SkinPanel(
        assetPath: skin.path(SkinAssetFiles.parchment),
        padding: const EdgeInsets.fromLTRB(12, 14, 8, 10),
        borderRadius: BorderRadius.circular(8),
        fallback: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAF0DC).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF7A5C20)),
          ),
        ),
        child: Row(
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${item.childName} · 🔁 ${l10n.dailyQuestBadge}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: item.isActive,
              activeColor: const Color(AppColors.gold),
              onChanged: (value) async {
                await ref.read(questRepositoryProvider).setRecurringQuestActive(
                      item.id,
                      value,
                    );
                refreshData(ref);
              },
            ),
          ],
        ),
      ),
    );
  }
}
