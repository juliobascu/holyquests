import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/constants/app_constants.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';

import 'skin_assets.dart';
import 'skin_registry.dart';

export 'skin_assets.dart';
export 'skin_registry.dart';

/// Skin visual activo (persistido en app_settings).
final activeSkinProvider = AsyncNotifierProvider<ActiveSkinNotifier, SkinDefinition>(
  ActiveSkinNotifier.new,
);

class ActiveSkinNotifier extends AsyncNotifier<SkinDefinition> {
  @override
  Future<SkinDefinition> build() async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    final stored = await ds.getValue(AppConstants.settingsKeySkin);
    return SkinRegistry.byId(stored ?? SkinRegistry.defaultSkinId);
  }

  Future<void> setSkin(String skinId) async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    await ds.setValue(AppConstants.settingsKeySkin, skinId);
    state = AsyncData(SkinRegistry.byId(skinId));
  }
}
