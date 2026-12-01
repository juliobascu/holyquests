/// Nombres de archivo de audio (MP3 u OGG). No cambiar sin actualizar manifest.
abstract final class SoundAssetFiles {
  static const questAccept = 'quest_accept.mp3';
  static const questApproved = 'quest_approved.mp3';
  static const redemptionRequest = 'redemption_request.mp3';
  static const redemptionFulfilled = 'redemption_fulfilled.mp3';
  static const achievementUnlock = 'achievement_unlock.mp3';
  static const buttonTap = 'button_tap.mp3';
}

/// Tipos de celebración visual + sonora.
enum KingdomCelebrationKind {
  questApproved,
  questAccepted,
  redemptionRequested,
  redemptionFulfilled,
  achievementUnlock,
  levelUp,
}

/// Eventos de juego que disparan un sonido.
enum SoundEvent {
  questAccept,
  questApproved,
  redemptionRequest,
  redemptionFulfilled,
  achievementUnlock,
  buttonTap,
}

SoundEvent? soundEventForCelebration(KingdomCelebrationKind kind) {
  return switch (kind) {
    KingdomCelebrationKind.questAccepted => SoundEvent.questAccept,
    KingdomCelebrationKind.questApproved => SoundEvent.questApproved,
    KingdomCelebrationKind.redemptionRequested => SoundEvent.redemptionRequest,
    KingdomCelebrationKind.redemptionFulfilled => SoundEvent.redemptionFulfilled,
    KingdomCelebrationKind.achievementUnlock => SoundEvent.achievementUnlock,
    KingdomCelebrationKind.levelUp => null,
  };
}

String soundFileForEvent(SoundEvent event) {
  return switch (event) {
    SoundEvent.questAccept => SoundAssetFiles.questAccept,
    SoundEvent.questApproved => SoundAssetFiles.questApproved,
    SoundEvent.redemptionRequest => SoundAssetFiles.redemptionRequest,
    SoundEvent.redemptionFulfilled => SoundAssetFiles.redemptionFulfilled,
    SoundEvent.achievementUnlock => SoundAssetFiles.achievementUnlock,
    SoundEvent.buttonTap => SoundAssetFiles.buttonTap,
  };
}

String soundAssetPath(String packId, String fileName) =>
    'sounds/$packId/$fileName';
