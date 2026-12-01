import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/constants/quest_constants.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../providers/quest_providers.dart';

/// Padre crea una nueva Quest para un hijo.
class CreateQuestScreen extends ConsumerStatefulWidget {
  const CreateQuestScreen({super.key});

  @override
  ConsumerState<CreateQuestScreen> createState() => _CreateQuestScreenState();
}

class _CreateQuestScreenState extends ConsumerState<CreateQuestScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String? _selectedChildId;
  String _category = QuestConstants.categories.first.$1;
  QuestRank _rank = QuestRank.d;
  bool _isDaily = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      _showError(l10n.questTitleRequired);
      return;
    }
    if (_selectedChildId == null) {
      _showError(l10n.selectHeroFirst);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(questRepositoryProvider).createQuest(
            title: _titleController.text,
            description: _descController.text,
            category: _category,
            xpReward: _rank.xpReward,
            coinReward: _rank.coinReward,
            childProfileId: _selectedChildId!,
            isDaily: _isDaily,
          );
      refreshData(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.questCreated)),
      );
      context.pop();
    } catch (_) {
      _showError(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _catLabel(AppLocalizations l10n, String code) => switch (code) {
        'spiritual' => l10n.catSpiritual,
        'service' => l10n.catService,
        'family' => l10n.catFamily,
        'health' => l10n.catHealth,
        'study' => l10n.catStudy,
        'responsibility' => l10n.catResponsibility,
        _ => code,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final childrenAsync = ref.watch(activeChildrenProvider);

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.createQuestTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.createQuestSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            RpgTextField(
              controller: _titleController,
              label: l10n.questTitle,
              hint: l10n.questTitleHint,
            ),
            const SizedBox(height: 16),
            RpgTextField(
              controller: _descController,
              label: l10n.questDescription,
              hint: l10n.questDescriptionHint,
            ),
            const SizedBox(height: 16),
            Text(l10n.assignToHero, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            childrenAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => Text(l10n.errorGeneric),
              data: (children) => Wrap(
                spacing: 8,
                children: children.map((c) {
                  final selected = _selectedChildId == c.id;
                  return ChoiceChip(
                    label: Text('${c.avatarEmoji} ${c.name}'),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedChildId = c.id),
                    selectedColor:
                        const Color(AppColors.gold).withValues(alpha: 0.3),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.questCategory, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: QuestConstants.categories.map((cat) {
                final selected = _category == cat.$1;
                return ChoiceChip(
                  label: Text('${cat.$2} ${_catLabel(l10n, cat.$1)}'),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat.$1),
                  selectedColor:
                      const Color(AppColors.gold).withValues(alpha: 0.3),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(l10n.questDifficulty, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: QuestRank.values.map((rank) {
                final selected = _rank == rank;
                return ChoiceChip(
                  label: Text('${l10n.questRank} ${rank.letter}'),
                  selected: selected,
                  onSelected: (_) => setState(() => _rank = rank),
                  selectedColor: rank.sealColor.withValues(alpha: 0.35),
                );
              }).toList(),
            ),
            Text(
              '${l10n.xpReward}: ${_rank.xpReward}  ·  ${l10n.coinReward}: ${_rank.coinReward}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.dailyQuestToggle, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(l10n.dailyQuestToggleHint),
              value: _isDaily,
              activeThumbColor: const Color(AppColors.gold),
              onChanged: (v) => setState(() => _isDaily = v),
            ),
            const SizedBox(height: 28),
            RpgButton(
              label: l10n.createQuestButton,
              icon: Icons.auto_stories,
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
