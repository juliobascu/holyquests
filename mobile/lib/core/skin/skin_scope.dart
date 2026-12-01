import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'skin_assets.dart';
import 'skin_provider.dart';
import 'skin_registry.dart';

/// Expone el [SkinDefinition] activo a todo el árbol de widgets.
class SkinScope extends InheritedWidget {
  const SkinScope({
    super.key,
    required this.skin,
    required super.child,
  });

  final SkinDefinition skin;

  static SkinDefinition of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SkinScope>();
    return scope?.skin ?? SkinRegistry.byId(SkinRegistry.defaultSkinId);
  }

  static SkinDefinition? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SkinScope>()?.skin;
  }

  @override
  bool updateShouldNotify(SkinScope oldWidget) => oldWidget.skin.id != skin.id;
}

/// Conecta [activeSkinProvider] con [SkinScope].
class SkinProviderScope extends ConsumerWidget {
  const SkinProviderScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = ref.watch(activeSkinProvider).value ??
        SkinRegistry.byId(SkinRegistry.defaultSkinId);
    return SkinScope(skin: skin, child: child);
  }
}
