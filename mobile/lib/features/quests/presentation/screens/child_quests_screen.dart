import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../providers/quest_providers.dart';
import '../screens/child_quest_detail_screen.dart';
import '../widgets/quest_card.dart';

/// Lista de Quests del hijo.
class ChildQuestsScreen extends ConsumerWidget {
  const ChildQuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final child = ref.watch(activeChildSessionProvider);
    if (child == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.childLogin);
      });
      return const SizedBox.shrink();
    }

    final questsAsync = ref.watch(childQuestsProvider(child.id));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.questHistory,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.childHome),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: questsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.errorGeneric)),
          data: (quests) {
            if (quests.isEmpty) {
              return Center(
                child: Text(l10n.noQuestsYet, textAlign: TextAlign.center),
              );
            }
            return ListView.separated(
              itemCount: quests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final q = quests[index];
                return QuestCard(
                  quest: q,
                  onTap: () => context.push(
                    AppRoutes.childQuestDetail(q.assignmentId),
                  ),
                  trailing: q.isDaily
                      ? Text(l10n.dailyQuestBadge, style: Theme.of(context).textTheme.labelSmall)
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
