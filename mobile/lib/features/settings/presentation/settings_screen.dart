import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/skin/skin_provider.dart';
import '../../../core/skin/skin_registry.dart';
import '../../../core/sound/sound_settings_provider.dart';
import '../../../core/widgets/rpg_button.dart';
import '../../../core/widgets/rpg_scaffold.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';

/// Pantalla de ajustes — idioma y tema visual.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeAsync = ref.watch(localeProvider);
    final skinAsync = ref.watch(activeSkinProvider);
    final soundAsync = ref.watch(soundEnabledProvider);
    final localeCode = localeAsync.value ?? 'es';

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.settings,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.language,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            localeAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Text(l10n.errorGeneric),
              data: (current) => Column(
                children: [
                  _LanguageOption(
                    label: l10n.spanish,
                    code: 'es',
                    isSelected: current == 'es',
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLocale('es');
                    },
                  ),
                  const SizedBox(height: 10),
                  _LanguageOption(
                    label: l10n.english,
                    code: 'en',
                    isSelected: current == 'en',
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLocale('en');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              l10n.soundEffects,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.soundEffectsHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(AppColors.textSecondary),
                  ),
            ),
            const SizedBox(height: 12),
            soundAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (enabled) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.soundEffects),
                value: enabled,
                activeThumbColor: const Color(AppColors.gold),
                onChanged: (v) async {
                  await ref.read(soundEnabledProvider.notifier).setEnabled(v);
                },
              ),
            ),
            const SizedBox(height: 28),
            Text(
              l10n.visualTheme,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.visualThemeHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(AppColors.textSecondary),
                  ),
            ),
            const SizedBox(height: 16),
            skinAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Text(l10n.errorGeneric),
              data: (currentSkin) => Column(
                children: [
                  for (final skin in SkinRegistry.all) ...[
                    _SkinOption(
                      label: skin.displayName(localeCode),
                      isSelected: currentSkin.id == skin.id,
                      onTap: () async {
                        await ref
                            .read(activeSkinProvider.notifier)
                            .setSkin(skin.id);
                      },
                    ),
                    if (skin.id != SkinRegistry.all.last.id)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const Spacer(),
            RpgButton(
              label: l10n.back,
              isSecondary: true,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.code,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String code;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SelectableTile(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}

class _SkinOption extends StatelessWidget {
  const _SkinOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SelectableTile(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? const Color(AppColors.gold).withValues(alpha: 0.15)
          : const Color(AppColors.surface),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(AppColors.gold)
                  : const Color(AppColors.surfaceLight),
            ),
          ),
          child: Row(
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (isSelected)
                const Icon(Icons.check, color: Color(AppColors.gold)),
            ],
          ),
        ),
      ),
    );
  }
}
