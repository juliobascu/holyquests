import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/widgets/rpg_card.dart';
import 'package:kingdom_quest/features/rewards/domain/entities/reward_entity.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Tarjeta de recompensa en catálogo o tienda.
class RewardCard extends StatelessWidget {
  const RewardCard({
    super.key,
    required this.reward,
    required this.onTap,
    this.trailing,
    this.subtitle,
  });

  final RewardEntity reward;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return RpgCard(
      onTap: onTap,
      child: Row(
        children: [
          Text(reward.icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward.title, style: theme.textTheme.titleMedium),
                if (reward.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    reward.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${reward.coinCost} 🪙',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Color(AppColors.gold),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(l10n.coins, style: theme.textTheme.bodyMedium),
            ],
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
