import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/widgets/rpg_card.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Tarjeta de Quest para listados padre/hijo.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.quest,
    required this.onTap,
    this.trailing,
  });

  final QuestAssignmentEntity quest;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return RpgCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(quest.icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quest.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  quest.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Chip(label: _statusLabel(l10n, quest.status)),
                    _Chip(label: _categoryLabel(l10n, quest.category)),
                    _Chip(label: '+${quest.xpReward} XP'),
                    _Chip(label: '+${quest.coinReward} 🪙'),
                  ],
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, QuestAssignmentStatus status) {
    return switch (status) {
      QuestAssignmentStatus.pending => l10n.statusPending,
      QuestAssignmentStatus.accepted => l10n.statusAccepted,
      QuestAssignmentStatus.inReview => l10n.statusInReview,
      QuestAssignmentStatus.approved => l10n.statusApproved,
      QuestAssignmentStatus.rejected => l10n.statusRejected,
    };
  }

  String _categoryLabel(AppLocalizations l10n, String category) {
    return switch (category) {
      'spiritual' => l10n.catSpiritual,
      'service' => l10n.catService,
      'family' => l10n.catFamily,
      'health' => l10n.catHealth,
      'study' => l10n.catStudy,
      'responsibility' => l10n.catResponsibility,
      _ => category,
    };
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(AppColors.gold).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.goldLight),
            ),
      ),
    );
  }
}
