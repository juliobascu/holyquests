import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/constants/app_constants.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';

/// Sonidos SFX activados (persistido en app_settings).
final soundEnabledProvider =
    AsyncNotifierProvider<SoundEnabledNotifier, bool>(SoundEnabledNotifier.new);

class SoundEnabledNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    final stored = await ds.getValue(AppConstants.settingsKeySoundEnabled);
    if (stored == null) return true;
    return stored == '1';
  }

  Future<void> setEnabled(bool enabled) async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    await ds.setValue(
      AppConstants.settingsKeySoundEnabled,
      enabled ? '1' : '0',
    );
    state = AsyncData(enabled);
  }
}
