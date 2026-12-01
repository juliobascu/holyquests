import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../core/skin/skin_provider.dart';
import '../core/skin/skin_registry.dart';
import '../core/skin/skin_scope.dart';
import '../features/family/presentation/providers/family_providers.dart';

/// Widget raíz de Kingdom Quest.
class KingdomQuestApp extends ConsumerWidget {
  const KingdomQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final localeCode = ref.watch(localeProvider).value ?? 'es';
    final skinId =
        ref.watch(activeSkinProvider).value?.id ?? SkinRegistry.defaultSkinId;

    return SkinProviderScope(
      child: MaterialApp.router(
        key: ValueKey('locale_${localeCode}_skin_$skinId'),
        title: 'Kingdom Quest',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        locale: Locale(localeCode),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    );
  }
}
