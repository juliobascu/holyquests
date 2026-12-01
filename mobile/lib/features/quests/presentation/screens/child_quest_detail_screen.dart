import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/effects/kingdom_celebration.dart';
import 'package:kingdom_quest/core/effects/rpg_entrance.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/fantasy_background.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../providers/quest_providers.dart';
import '../widgets/quest_parchment_detail.dart';

/// Detalle de misión en pergamino del gremio.
class ChildQuestDetailScreen extends ConsumerWidget {
  const ChildQuestDetailScreen({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final questAsync = ref.watch(questAssignmentProvider(assignmentId));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.questDetail,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: FantasyBackground(
        child: questAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (quest) {
            if (quest == null) return Center(child: Text(l10n.errorGeneric));

            return RpgEntrance(
              child: QuestParchmentDetail(
                quest: quest,
                l10n: l10n,
                onAccept: quest.status == QuestAssignmentStatus.pending
                    ? () async {
                        await ref
                            .read(questRepositoryProvider)
                            .acceptQuest(assignmentId);
                        refreshData(ref);
                        if (context.mounted) {
                          await KingdomCelebration.show(
                            context,
                            title: l10n.questAcceptedCelebration,
                            subtitle: l10n.questAcceptedCelebrationHint,
                            kind: KingdomCelebrationKind.questAccepted,
                          );
                        }
                      }
                    : null,
                onSubmitEvidence:
                    quest.status == QuestAssignmentStatus.accepted ||
                            quest.status == QuestAssignmentStatus.rejected
                        ? () => context.push(
                              AppRoutes.submitEvidence(assignmentId),
                            )
                        : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
