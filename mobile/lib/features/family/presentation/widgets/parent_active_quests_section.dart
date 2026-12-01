import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/app/router/app_routes.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/features/quests/presentation/widgets/quest_rank_seal.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Lista de misiones activas en el reino (vista padre).
class ParentActiveQuestsSection extends StatelessWidget {
  const ParentActiveQuestsSection({
    super.key,
    required this.quests,
    required this.l10n,
  });

  final List<QuestAssignmentEntity> quests;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (quests.isEmpty) {
      return Text(
        l10n.parentNoActiveQuests,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(AppColors.textSecondary),
            ),
      );
    }

    return Column(
      children: quests
          .map((q) => _ActiveQuestRow(quest: q, l10n: l10n))
          .toList(),
    );
  }
}

class _ActiveQuestRow extends StatelessWidget {
  const _ActiveQuestRow({required this.quest, required this.l10n});

  final QuestAssignmentEntity quest;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final theme = Theme.of(context);
    final rank = QuestRank.fromXpReward(quest.xpReward);
    final statusLabel = _statusLabel(l10n, quest.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: quest.status == QuestAssignmentStatus.inReview
              ? () => context.push(AppRoutes.parentReview)
              : null,
          borderRadius: BorderRadius.circular(8),
          child: SkinPanel(
            assetPath: skin.path(SkinAssetFiles.parchment),
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
            borderRadius: BorderRadius.circular(8),
            fallback: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFAF0DC).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF7A5C20)),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                QuestRankSeal(rank: rank, size: 34),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${quest.childName}${quest.isDaily ? ' · 🔁' : ''}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _StatusChip(label: statusLabel, status: quest.status),
                    ],
                  ),
                ),
                if (quest.status == QuestAssignmentStatus.inReview)
                  const Icon(Icons.chevron_right, color: Color(AppColors.gold)),
              ],
            ),
          ),
        ),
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
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.status});

  final String label;
  final QuestAssignmentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      QuestAssignmentStatus.inReview => const Color(AppColors.gold),
      QuestAssignmentStatus.accepted => const Color(AppColors.xpBar),
      QuestAssignmentStatus.rejected => const Color(AppColors.error),
      _ => const Color(AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
