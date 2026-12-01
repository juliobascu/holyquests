import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/core/widgets/rpg_button.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/features/quests/presentation/widgets/quest_rank_seal.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Detalle de misión como pergamino del gremio (PNG intercambiable).
class QuestParchmentDetail extends StatelessWidget {
  const QuestParchmentDetail({
    super.key,
    required this.quest,
    required this.l10n,
    required this.onAccept,
    required this.onSubmitEvidence,
  });

  final QuestAssignmentEntity quest;
  final AppLocalizations l10n;
  final FutureOr<void> Function()? onAccept;
  final FutureOr<void> Function()? onSubmitEvidence;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final rank = QuestRank.fromXpReward(quest.xpReward);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: SkinPanel(
                  assetPath: skin.path(SkinAssetFiles.parchmentDetail),
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
                  borderRadius: BorderRadius.circular(12),
                  fallback: const _CodedDetailParchment(),
                  child: _DetailBody(
                    quest: quest,
                    l10n: l10n,
                    rank: rank,
                    theme: theme,
                    onAccept: onAccept,
                    onSubmitEvidence: onSubmitEvidence,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: SkinImage(
                    assetPath: skin.path(SkinAssetFiles.pin),
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                    fallback: Text(
                      quest.isDaily ? '📌 🔁' : '📌',
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.quest,
    required this.l10n,
    required this.rank,
    required this.theme,
    required this.onAccept,
    required this.onSubmitEvidence,
  });

  final QuestAssignmentEntity quest;
  final AppLocalizations l10n;
  final QuestRank rank;
  final ThemeData theme;
  final FutureOr<void> Function()? onAccept;
  final FutureOr<void> Function()? onSubmitEvidence;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestRankSeal(rank: rank, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${quest.icon} ${quest.title}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF2A1D14),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (quest.isDaily)
                    Text(
                      l10n.dailyQuestBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF6B4E9B),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.questRequirements,
          style: theme.textTheme.titleSmall?.copyWith(
            color: const Color(0xFF4A3728),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          quest.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: const Color(0xFF3D2B1F),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        _RewardRow(label: l10n.xpReward, value: '+${quest.xpReward}'),
        _RewardRow(label: l10n.coinReward, value: '+${quest.coinReward} 🪙'),
        const SizedBox(height: 20),
        _QuestActions(
          quest: quest,
          l10n: l10n,
          onAccept: onAccept,
          onSubmitEvidence: onSubmitEvidence,
        ),
      ],
    );
  }
}

class _CodedDetailParchment extends StatelessWidget {
  const _CodedDetailParchment();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8EDD4), Color(0xFFE8D4A8)],
        ),
        border: Border.all(color: const Color(0xFF8B6914), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const SizedBox(width: double.infinity),
    );
  }
}

class _QuestActions extends StatelessWidget {
  const _QuestActions({
    required this.quest,
    required this.l10n,
    required this.onAccept,
    required this.onSubmitEvidence,
  });

  final QuestAssignmentEntity quest;
  final AppLocalizations l10n;
  final FutureOr<void> Function()? onAccept;
  final FutureOr<void> Function()? onSubmitEvidence;

  @override
  Widget build(BuildContext context) {
    if (quest.status == QuestAssignmentStatus.pending && onAccept != null) {
      return RpgButton(
        label: l10n.acceptQuest,
        icon: Icons.shield,
        onPressed: onAccept,
      );
    }
    if ((quest.status == QuestAssignmentStatus.accepted ||
            quest.status == QuestAssignmentStatus.rejected) &&
        onSubmitEvidence != null) {
      return RpgButton(
        label: l10n.submitEvidence,
        icon: Icons.upload_file,
        onPressed: onSubmitEvidence,
      );
    }
    if (quest.status == QuestAssignmentStatus.inReview) {
      return Text(
        l10n.waitingParentReview,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF4A3728),
            ),
      );
    }
    if (quest.status == QuestAssignmentStatus.approved) {
      return Text(
        l10n.questApprovedMsg,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(AppColors.success),
            ),
      );
    }
    if (quest.status == QuestAssignmentStatus.rejected) {
      return Text(
        quest.reviewComment ?? l10n.questRejectedMsg,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF8B4513),
            ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: Color(0xFF4A3728))),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF2A1D14),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
