/// Nombres de archivo PNG del skin (no cambiar sin actualizar manifest).
abstract final class SkinAssetFiles {
  static const background = 'background.png';
  static const backgroundParent = 'background_parent.png';
  static const guildBoard = 'guild_board.png';
  static const parchment = 'parchment.png';
  static const parchmentCompleted = 'parchment_completed.png';
  static const parchmentDetail = 'parchment_detail.png';
  static const pin = 'pin.png';
  static const heroFrame = 'hero_frame.png';
  static const hudPanel = 'hud_panel.png';
  static const parentPanel = 'parent_panel.png';
  static const buttonPrimary = 'button_primary.png';
  static const buttonSecondary = 'button_secondary.png';
}

/// Definición de un paquete visual intercambiable.
class SkinDefinition {
  const SkinDefinition({
    required this.id,
    required this.displayNameEs,
    required this.displayNameEn,
  });

  final String id;
  final String displayNameEs;
  final String displayNameEn;

  String path(String fileName) => 'assets/skins/$id/$fileName';

  String displayName(String locale) =>
      locale.startsWith('en') ? displayNameEn : displayNameEs;
}
