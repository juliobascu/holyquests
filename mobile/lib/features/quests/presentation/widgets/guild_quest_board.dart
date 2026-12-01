import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/app/router/app_routes.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';
import 'package:kingdom_quest/core/effects/rpg_entrance.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/features/quests/presentation/widgets/quest_rank_seal.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Tablero de misiones estilo gremio RPG (PNG intercambiables).
class GuildQuestBoard extends StatelessWidget {
  const GuildQuestBoard({
    super.key,
    required this.quests,
    required this.l10n,
  });

  final List<QuestAssignmentEntity> quests;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final daily = quests.where((q) => q.isDaily).toList();
    final special = quests.where((q) => !q.isDaily).toList();

    return SkinPanel(
      assetPath: skin.path(SkinAssetFiles.guildBoard),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      borderRadius: BorderRadius.circular(4),
      fallback: const _CodedGuildBoardShell(),
      child: _BoardContent(
        quests: quests,
        daily: daily,
        special: special,
        l10n: l10n,
      ),
    );
  }
}

class _BoardContent extends StatelessWidget {
  const _BoardContent({
    required this.quests,
    required this.daily,
    required this.special,
    required this.l10n,
  });

  final List<QuestAssignmentEntity> quests;
  final List<QuestAssignmentEntity> daily;
  final List<QuestAssignmentEntity> special;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: RpgShimmer(
            child: Text(
              l10n.availableQuests.toUpperCase(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(AppColors.goldLight),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            l10n.guildBoardSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFFB8A088),
                ),
          ),
        ),
        const SizedBox(height: 18),
        if (quests.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.guildBoardEmpty,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFD4C4A8),
                    ),
              ),
            ),
          )
        else ...[
          if (daily.isNotEmpty) ...[
            _SectionLabel(label: l10n.guildDailyQuests),
            const SizedBox(height: 10),
            ...daily.asMap().entries.map(
              (e) => RpgEntrance(
                delayMs: 80 + e.key * 70,
                child: GuildQuestPinnedCard(
                  quest: e.value,
                  l10n: l10n,
                  onTap: () => context.push(
                    AppRoutes.childQuestDetail(e.value.assignmentId),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (special.isNotEmpty) ...[
            _SectionLabel(label: l10n.guildSpecialQuests),
            const SizedBox(height: 10),
            ...special.asMap().entries.map(
              (e) => RpgEntrance(
                delayMs: 80 + (daily.length + e.key) * 70,
                child: GuildQuestPinnedCard(
                  quest: e.value,
                  l10n: l10n,
                  onTap: () => context.push(
                    AppRoutes.childQuestDetail(e.value.assignmentId),
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _CodedGuildBoardShell extends StatelessWidget {
  const _CodedGuildBoardShell();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: const Color(0xFF3D2817),
        border: Border.all(color: const Color(0xFF5C4033), width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const SizedBox(width: double.infinity),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: const Color(0xFFE8C878),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

/// Pergamino clavado con sello de rango (PNG intercambiables).
class GuildQuestPinnedCard extends StatelessWidget {
  const GuildQuestPinnedCard({
    super.key,
    required this.quest,
    required this.l10n,
    required this.onTap,
  });

  final QuestAssignmentEntity quest;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    final theme = Theme.of(context);
    final tilt = (quest.assignmentId.hashCode % 7 - 3) * 0.012;
    final approved = quest.status == QuestAssignmentStatus.approved;
    final rank = QuestRank.fromXpReward(quest.xpReward);
    final parchmentFile = approved
        ? SkinAssetFiles.parchmentCompleted
        : SkinAssetFiles.parchment;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Transform.rotate(
        angle: tilt,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SkinPanel(
                  assetPath: skin.path(parchmentFile),
                  padding: const EdgeInsets.fromLTRB(12, 22, 14, 14),
                  borderRadius: BorderRadius.circular(8),
                  fallback: _CodedParchment(approved: approved),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      QuestRankSeal(rank: rank, size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              quest.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: const Color(0xFF2A1D14),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              quest.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF4A3728),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${l10n.questReward}: ${quest.coinReward} 🪙',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF6B4E00),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SkinImage(
                      assetPath: skin.path(SkinAssetFiles.pin),
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                      fallback: Icon(
                        Icons.push_pin,
                        size: 22,
                        color: approved
                            ? const Color(AppColors.success)
                            : const Color(0xFF8B4513),
                      ),
                    ),
                  ),
                ),
                if (quest.isDaily)
                  const Positioned(
                    top: 4,
                    right: 8,
                    child: Text('🔁', style: TextStyle(fontSize: 14)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodedParchment extends StatelessWidget {
  const _CodedParchment({required this.approved});

  final bool approved;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: approved
              ? [const Color(0xFFD8ECD8), const Color(0xFFC0DCC0)]
              : [const Color(0xFFFAF0DC), const Color(0xFFE5D4A8)],
        ),
        border: Border.all(
          color: approved
              ? const Color(AppColors.success)
              : const Color(0xFF7A5C20),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(3, 5),
          ),
        ],
      ),
    );
  }
}
