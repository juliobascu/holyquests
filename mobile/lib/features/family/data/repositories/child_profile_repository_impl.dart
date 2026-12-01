import 'package:kingdom_quest/core/constants/app_constants.dart';
import 'package:kingdom_quest/core/utils/pin_hasher.dart';
import 'package:kingdom_quest/database/datasources/child_profile_local_datasource.dart';
import 'package:kingdom_quest/database/models/child_profile_row.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/child_profile_entity.dart';
import '../../domain/repositories/child_profile_repository.dart';
import '../mappers/child_profile_mapper.dart';

/// Implementación SQLite del repositorio de hijos.
class ChildProfileRepositoryImpl implements ChildProfileRepository {
  ChildProfileRepositoryImpl(this._dataSource);

  final ChildProfileLocalDataSource _dataSource;
  static const _uuid = Uuid();

  @override
  Stream<List<ChildProfileEntity>> watchActiveProfiles() {
    return _dataSource
        .watchActiveProfiles()
        .map(ChildProfileMapper.toEntityList);
  }

  @override
  Future<List<ChildProfileEntity>> getActiveProfiles() async {
    final rows = await _dataSource.getActiveProfiles();
    return ChildProfileMapper.toEntityList(rows);
  }

  @override
  Future<ChildProfileEntity?> getById(String id) async {
    final row = await _dataSource.getById(id);
    return row == null ? null : ChildProfileMapper.toEntity(row);
  }

  @override
  Future<int> countActive() => _dataSource.countActive();

  @override
  Future<ChildProfileEntity> create({
    required String name,
    required String pin,
    required String avatarEmoji,
  }) async {
    final count = await countActive();
    if (count >= AppConstants.maxChildrenMvp) {
      throw StateError('MAX_CHILDREN_REACHED');
    }

    final id = _uuid.v4();
    final row = ChildProfileRow(
      id: id,
      name: name.trim(),
      pinHash: PinHasher.hash(pin),
      avatarEmoji: avatarEmoji,
      level: 1,
      currentXp: 0,
      coins: 0,
      streak: 0,
      lastActivityDate: null,
      streakShields: 1,
      streakShieldWeek: null,
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _dataSource.insert(row);
    return ChildProfileMapper.toEntity(row);
  }

  @override
  Future<bool> verifyPin(String profileId, String pin) async {
    final row = await _dataSource.getById(profileId);
    if (row == null) return false;
    return PinHasher.verify(pin, row.pinHash);
  }

  @override
  Future<void> deactivate(String id) => _dataSource.deactivate(id);
}
