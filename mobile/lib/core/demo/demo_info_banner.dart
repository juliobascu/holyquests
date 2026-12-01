import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/demo/demo_seed_constants.dart';
import 'package:kingdom_quest/core/widgets/rpg_card.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Tarjeta con instrucciones del mundo demo.
class DemoInfoBanner extends StatelessWidget {
  const DemoInfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return RpgCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏰', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.demoBannerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(AppColors.gold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.demoBannerHeroes, style: theme.textTheme.bodyMedium),
          Text(
            '• ${DemoSeedConstants.mateoName} — PIN ${DemoSeedConstants.mateoPin}',
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            '• ${DemoSeedConstants.sofiaName} — PIN ${DemoSeedConstants.sofiaPin}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Text(l10n.demoBannerParent, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
