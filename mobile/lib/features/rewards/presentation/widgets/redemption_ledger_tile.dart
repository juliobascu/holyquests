import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/widgets/rpg_card.dart';
import 'package:kingdom_quest/features/rewards/domain/entities/reward_entity.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Fila del registro de canjes.
class RedemptionLedgerTile extends StatelessWidget {
  const RedemptionLedgerTile({
    super.key,
    required this.redemption,
    required this.l10n,
    this.showChildName = false,
    this.onFulfill,
    this.onCancel,
  });

  final RedemptionEntity redemption;
  final AppLocalizations l10n;
  final bool showChildName;
  final VoidCallback? onFulfill;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFmt = DateFormat.yMMMd(Localizations.localeOf(context).languageCode);
    final statusLabel = redemption.isPending
        ? l10n.redemptionPending
        : redemption.isFulfilled
            ? l10n.redemptionFulfilled
            : l10n.redemptionCancelled;
    final statusColor = redemption.isPending
        ? const Color(AppColors.gold)
        : redemption.isFulfilled
            ? const Color(AppColors.success)
            : const Color(AppColors.error);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RpgCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(redemption.rewardIcon, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        redemption.rewardTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (showChildName)
                        Text(
                          redemption.childName,
                          style: theme.textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelMedium?.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
            if (redemption.rewardDescription.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(redemption.rewardDescription, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 8),
            Text(
              '${l10n.redemptionRequestedDate}: ${dateFmt.format(redemption.requestedAt)}',
              style: theme.textTheme.bodySmall,
            ),
            if (redemption.resolvedAt != null)
              Text(
                '${l10n.redemptionResolvedDate}: ${dateFmt.format(redemption.resolvedAt!)}',
                style: theme.textTheme.bodySmall,
              ),
            Text('${redemption.coinCost} 🪙', style: theme.textTheme.bodyMedium),
            if (redemption.isPending && (onFulfill != null || onCancel != null))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onCancel != null)
                      TextButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel_outlined),
                        label: Text(l10n.rejectQuest),
                      ),
                    if (onFulfill != null)
                      FilledButton.icon(
                        onPressed: onFulfill,
                        icon: const Icon(Icons.check),
                        label: Text(l10n.markDelivered),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
