import '../entities/child_profile_entity.dart';

/// Contrato del repositorio de perfiles hijo.
abstract class ChildProfileRepository {
  Stream<List<ChildProfileEntity>> watchActiveProfiles();

  Future<List<ChildProfileEntity>> getActiveProfiles();

  Future<ChildProfileEntity?> getById(String id);

  Future<int> countActive();

  Future<ChildProfileEntity> create({
    required String name,
    required String pin,
    required String avatarEmoji,
  });

  Future<bool> verifyPin(String profileId, String pin);

  Future<void> deactivate(String id);
}
