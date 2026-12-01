import 'skin_assets.dart';

/// Skins disponibles en assets/skins/{id}/.
abstract final class SkinRegistry {
  static const defaultSkinId = 'default';

  static const all = [
    SkinDefinition(
      id: 'default',
      displayNameEs: 'Reino Clásico',
      displayNameEn: 'Classic Kingdom',
    ),
    SkinDefinition(
      id: 'custom',
      displayNameEs: 'Mi Diseño',
      displayNameEn: 'My Design',
    ),
  ];

  static SkinDefinition byId(String id) {
    for (final skin in all) {
      if (skin.id == id) return skin;
    }
    return all.first;
  }
}
