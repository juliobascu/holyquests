import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/effects/kingdom_celebration.dart';
import 'package:kingdom_quest/core/effects/rpg_entrance.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/l10n/achievement_l10n.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../providers/quest_providers.dart';
import '../widgets/evidence_display_tile.dart';
import '../widgets/quest_card.dart';

/// Cola de revisión del padre.
class ParentReviewScreen extends ConsumerWidget {
  const ParentReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final reviewsAsync = ref.watch(pendingReviewsProvider);

    return RpgScaffold(
      useParentBackground: true,
      appBar: RpgAppBar(
        title: l10n.reviewQueue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: reviewsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (items) {
            if (items.isEmpty) {
              return Center(child: Text(l10n.noReviewsPending));
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final q = items[index];
                return RpgEntrance(
                  delayMs: index * 60,
                  child: QuestCard(
                    quest: q,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ReviewDetailScreen(assignmentId: q.assignmentId),
                      ),
                    ),
                    trailing: Text(q.childName),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Padre revisa evidencia y aprueba/rechaza.
class ReviewDetailScreen extends ConsumerStatefulWidget {
  const ReviewDetailScreen({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  ConsumerState<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends ConsumerState<ReviewDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _approve(QuestAssignmentEntity quest) async {
    final l10n = AppLocalizations.of(context)!;
    final unlocked =
        await ref.read(questRepositoryProvider).approveQuest(widget.assignmentId);
    refreshData(ref);
    if (!mounted) return;

    await KingdomCelebration.show(
      context,
      title: l10n.questApprovedCelebration,
      subtitle: '+${quest.xpReward} XP · +${quest.coinReward} 🪙',
      kind: KingdomCelebrationKind.questApproved,
    );

    if (unlocked.isNotEmpty && mounted) {
      await KingdomCelebration.show(
        context,
        title: l10n.achievementUnlockedCelebration,
        subtitle: l10n.achievementTitle(unlocked.first),
        kind: KingdomCelebrationKind.achievementUnlock,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _reject() async {
    await ref.read(questRepositoryProvider).rejectQuest(
          widget.assignmentId,
          comment: _commentController.text.trim(),
        );
    refreshData(ref);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final questAsync = ref.watch(questAssignmentProvider(widget.assignmentId));
    final evidencesAsync =
        ref.watch(questEvidencesProvider(widget.assignmentId));

    return RpgScaffold(
      useParentBackground: true,
      appBar: RpgAppBar(title: l10n.reviewQuest),
      body: questAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (quest) {
          if (quest == null) return Center(child: Text(l10n.errorGeneric));

          final evidences = evidencesAsync.valueOrNull ?? [];

          return RpgEntrance(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${quest.childName} — ${quest.title}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(quest.description),
                  const SizedBox(height: 16),
                  Text(
                    l10n.evidenceLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...evidences.map(
                    (e) => EvidenceDisplayTile(evidence: e, l10n: l10n),
                  ),
                  const SizedBox(height: 16),
                  RpgTextField(
                    controller: _commentController,
                    label: l10n.reviewComment,
                    hint: l10n.reviewCommentHint,
                  ),
                  const SizedBox(height: 20),
                  RpgButton(
                    label: l10n.approveQuest,
                    icon: Icons.check_circle,
                    onPressed: () => _approve(quest),
                  ),
                  const SizedBox(height: 10),
                  RpgButton(
                    label: l10n.rejectQuest,
                    icon: Icons.cancel_outlined,
                    isSecondary: true,
                    onPressed: _reject,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
