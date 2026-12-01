import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Acciones rápidas del panel padre (fila horizontal con badges).
class ParentQuickActions extends StatelessWidget {
  const ParentQuickActions({
    super.key,
    required this.l10n,
    required this.pendingReviews,
    required this.pendingRedemptions,
    required this.onReview,
    required this.onRewards,
    required this.onCreateQuest,
    required this.onCreateReward,
    required this.onLedger,
  });

  final AppLocalizations l10n;
  final int pendingReviews;
  final int pendingRedemptions;
  final VoidCallback onReview;
  final VoidCallback onRewards;
  final VoidCallback onCreateQuest;
  final VoidCallback onCreateReward;
  final VoidCallback onLedger;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ActionChip(
            icon: Icons.rate_review,
            label: l10n.reviewQueue,
            badge: pendingReviews,
            onTap: onReview,
          ),
          const SizedBox(width: 10),
          _ActionChip(
            icon: Icons.card_giftcard,
            label: l10n.rewardsCatalog,
            badge: pendingRedemptions,
            onTap: onRewards,
          ),
          const SizedBox(width: 10),
          _ActionChip(
            icon: Icons.auto_stories,
            label: l10n.createQuestButton,
            onTap: onCreateQuest,
          ),
          const SizedBox(width: 10),
          _ActionChip(
            icon: Icons.redeem,
            label: l10n.createRewardButton,
            onTap: onCreateReward,
          ),
          const SizedBox(width: 10),
          _ActionChip(
            icon: Icons.receipt_long,
            label: l10n.openRedemptionLedger,
            onTap: onLedger,
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(AppColors.surface).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(AppColors.gold).withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: const Color(AppColors.gold), size: 22),
                  if (badge > 0)
                    Positioned(
                      right: -10,
                      top: -8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(AppColors.error),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
