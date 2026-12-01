import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/rpg_card.dart';
import '../../domain/entities/child_profile_entity.dart';

/// Tarjeta de perfil de hijo en el dashboard del padre.
class ChildProfileCard extends StatelessWidget {
  const ChildProfileCard({super.key, required this.profile});

  final ChildProfileEntity profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RpgCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(AppColors.surfaceLight),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(AppColors.gold).withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              profile.avatarEmoji,
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _StatChip(
                      label: 'Lv.${profile.level}',
                      color: const Color(AppColors.gold),
                    ),
                    const SizedBox(width: 8),
                    _StatChip(
                      label: '${profile.coins} 🪙',
                      color: const Color(AppColors.coin),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${profile.currentXp} XP',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(AppColors.xpBar),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '🔥 ${profile.streak}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
      ),
    );
  }
}
