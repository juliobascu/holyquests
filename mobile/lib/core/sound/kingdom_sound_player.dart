import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/skin/skin_provider.dart';
import 'package:kingdom_quest/core/skin/skin_registry.dart';

import 'sound_assets.dart';
import 'sound_settings_provider.dart';

export 'sound_assets.dart';

/// Reproduce SFX del pack activo (misma carpeta que el tema visual).
class KingdomSoundPlayer {
  KingdomSoundPlayer(this._ref);

  final Ref _ref;
  final AudioPlayer _player = AudioPlayer();

  String get _packId =>
      _ref.read(activeSkinProvider).value?.id ?? SkinRegistry.defaultSkinId;

  bool get _enabled => _ref.read(soundEnabledProvider).value ?? true;

  Future<void> playEvent(SoundEvent event) async {
    await playFile(soundFileForEvent(event));
  }

  Future<void> playForCelebration(KingdomCelebrationKind kind) async {
    final event = soundEventForCelebration(kind);
    if (event != null) await playEvent(event);
  }

  Future<void> playFile(String fileName) async {
    if (!_enabled) return;
    final base = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    const extensions = ['.mp3', '.wav', '.ogg'];
    await _player.stop();
    for (final ext in extensions) {
      final assetKey = 'assets/${soundAssetPath(_packId, '$base$ext')}';
      try {
        await rootBundle.load(assetKey);
      } catch (_) {
        continue;
      }
      try {
        await _player.play(AssetSource(soundAssetPath(_packId, '$base$ext')));
        return;
      } catch (_) {
        // Prueba siguiente formato.
      }
    }
  }

  void dispose() {
    _player.dispose();
  }
}

final kingdomSoundPlayerProvider = Provider<KingdomSoundPlayer>((ref) {
  final player = KingdomSoundPlayer(ref);
  ref.onDispose(player.dispose);
  return player;
});
