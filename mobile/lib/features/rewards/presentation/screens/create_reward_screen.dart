import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/constants/reward_constants.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../../../quests/presentation/providers/quest_providers.dart';
import '../providers/reward_providers.dart';

/// Padre crea una recompensa canjeable.
class CreateRewardScreen extends ConsumerStatefulWidget {
  const CreateRewardScreen({super.key});

  @override
  ConsumerState<CreateRewardScreen> createState() => _CreateRewardScreenState();
}

class _CreateRewardScreenState extends ConsumerState<CreateRewardScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _costController = TextEditingController(text: '20');
  String _icon = RewardConstants.icons.first;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rewardTitleRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(rewardRepositoryProvider).createReward(
            title: _titleController.text,
            description: _descController.text,
            coinCost: int.tryParse(_costController.text) ?? 20,
            icon: _icon,
          );
      refreshData(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rewardCreated)),
      );
      context.pop();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.createRewardTitle,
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
            Text(l10n.createRewardSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            RpgTextField(
              controller: _titleController,
              label: l10n.rewardTitle,
              hint: l10n.rewardTitleHint,
            ),
            const SizedBox(height: 16),
            RpgTextField(
              controller: _descController,
              label: l10n.rewardDescription,
              hint: l10n.rewardDescriptionHint,
            ),
            const SizedBox(height: 16),
            RpgTextField(
              controller: _costController,
              label: l10n.rewardCost,
              hint: '20',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Text(l10n.chooseRewardIcon, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: RewardConstants.icons.map((emoji) {
                final selected = _icon == emoji;
                return GestureDetector(
                  onTap: () => setState(() => _icon = emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? Color(AppColors.gold).withValues(alpha: 0.2)
                          : Color(AppColors.surface),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? Color(AppColors.gold) : Color(AppColors.surfaceLight),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            RpgButton(
              label: l10n.createRewardButton,
              icon: Icons.card_giftcard,
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
