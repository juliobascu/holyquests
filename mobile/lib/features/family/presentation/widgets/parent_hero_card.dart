import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/features/family/domain/entities/child_profile_entity.dart';

/// Tarjeta de héroe en el salón real (marco PNG + stats).
class ParentHeroCard extends StatelessWidget {
  const ParentHeroCard({super.key, required this.profile});

  final ChildProfileEntity profile;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 68,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SkinImage(
                  assetPath: skin.path(SkinAssetFiles.heroFrame),
                  fit: BoxFit.fill,
                  fallback: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A1D14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(AppColors.goldDark),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                Text(profile.avatarEmoji, style: const TextStyle(fontSize: 28)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Lv.${profile.level} · ${profile.coins} 🪙 · 🔥 ${profile.streak}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: profile.xpProgress,
                    minHeight: 6,
                    backgroundColor: const Color(AppColors.surfaceLight),
                    color: const Color(AppColors.xpBar),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
