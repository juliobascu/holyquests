import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/demo/demo_info_banner.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/widgets/rpg_button.dart';
import '../../../core/widgets/rpg_scaffold.dart';

/// Pantalla inicial: elegir rol Padre o Hijo.
class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final demoAsync = ref.watch(demoLoadedProvider);

    return RpgScaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const Spacer(flex: 1),
            demoAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (loaded) => loaded
                  ? const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: DemoInfoBanner(),
                    )
                  : const SizedBox.shrink(),
            ),
            Text('⚔️', style: theme.textTheme.displayLarge?.copyWith(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              l10n.welcomeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.welcomeSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const Spacer(flex: 3),
            RpgButton(
              label: l10n.iAmParent,
              icon: Icons.shield_outlined,
              onPressed: () => context.push(AppRoutes.parentHome),
            ),
            const SizedBox(height: 14),
            RpgButton(
              label: l10n.iAmChild,
              icon: Icons.auto_awesome,
              isSecondary: true,
              onPressed: () => context.push(AppRoutes.childLogin),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.settings),
              icon: const Icon(Icons.language, size: 20),
              label: Text(l10n.language),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
