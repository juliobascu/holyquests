import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';
import 'package:kingdom_quest/core/effects/rpg_entrance.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/features/family/domain/entities/child_profile_entity.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Panel de stats del héroe (PNG intercambiables).
class HeroJournalHud extends StatelessWidget {
  const HeroJournalHud({
    super.key,
    required this.child,
    required this.l10n,
    required this.locale,
  });

  final ChildProfileEntity child;
  final AppLocalizations l10n;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final theme = Theme.of(context);
    final title = HeroTitleHelper.titleForLevel(child.level, locale);

    return SkinPanel(
      assetPath: skin.path(SkinAssetFiles.hudPanel),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      fallback: const _CodedHudShell(),
      child: _HudBody(
        child: child,
        l10n: l10n,
        title: title,
        theme: theme,
        skin: skin,
      ),
    );
  }
}

class _HudBody extends StatelessWidget {
  const _HudBody({
    required this.child,
    required this.l10n,
    required this.title,
    required this.theme,
    required this.skin,
  });

  final ChildProfileEntity child;
  final AppLocalizations l10n;
  final String title;
  final ThemeData theme;
  final SkinDefinition skin;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PortraitFrame(emoji: child.avatarEmoji, skin: skin),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                child.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: const Color(AppColors.goldLight),
                ),
              ),
              Text(
                '${l10n.level} ${child.level} · $title',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(AppColors.textSecondary),
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              _StatBar(
                label: l10n.experience,
                value: child.xpProgress,
                display: '${child.currentXp}/${child.xpForNextLevel}',
                color: const Color(AppColors.xpBar),
              ),
              const SizedBox(height: 8),
              _StatBar(
                label: l10n.coins,
                value: (child.coins / 200).clamp(0.0, 1.0),
                display: '${child.coins} 🪙',
                color: const Color(AppColors.coin),
              ),
              const SizedBox(height: 6),
              Text(
                '🔥 ${l10n.dailyStreak}: ${child.streak}  ·  🛡️ ${child.streakShields}',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodedHudShell extends StatelessWidget {
  const _CodedHudShell();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(AppColors.surface).withValues(alpha: 0.95),
            const Color(0xFF1E1A2E).withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(AppColors.gold), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(AppColors.purple).withValues(alpha: 0.3),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _PortraitFrame extends StatelessWidget {
  const _PortraitFrame({required this.emoji, required this.skin});

  final String emoji;
  final SkinDefinition skin;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 88,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SkinImage(
            assetPath: skin.path(SkinAssetFiles.heroFrame),
            fit: BoxFit.fill,
            fallback: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A1D14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(AppColors.goldDark),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
            ),
          ),
          Text(emoji, style: const TextStyle(fontSize: 40)),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.value,
    required this.display,
    required this.color,
  });

  final String label;
  final double value;
  final String display;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(display, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animated, _) => LinearProgressIndicator(
              value: animated,
              minHeight: 10,
              backgroundColor: const Color(AppColors.surfaceLight),
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
