import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/constants/app_constants.dart';
import 'package:kingdom_quest/database/database_helper.dart';
import 'package:kingdom_quest/database/datasources/app_settings_local_datasource.dart';
import 'package:kingdom_quest/database/datasources/child_profile_local_datasource.dart';
import 'package:kingdom_quest/features/family/data/repositories/child_profile_repository_impl.dart';
import 'package:kingdom_quest/features/family/domain/entities/child_profile_entity.dart';
import 'package:kingdom_quest/features/family/domain/repositories/child_profile_repository.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  final helper = DatabaseHelper.instance;
  ref.onDispose(helper.close);
  return helper;
});

final childProfileLocalDataSourceProvider =
    Provider<ChildProfileLocalDataSource>((ref) {
  return ChildProfileLocalDataSource(ref.watch(databaseHelperProvider));
});

final appSettingsLocalDataSourceProvider =
    Provider<AppSettingsLocalDataSource>((ref) {
  return AppSettingsLocalDataSource(ref.watch(databaseHelperProvider));
});

final childProfileRepositoryProvider = Provider<ChildProfileRepository>((ref) {
  return ChildProfileRepositoryImpl(
    ref.watch(childProfileLocalDataSourceProvider),
  );
});

final activeChildrenProvider =
    StreamProvider<List<ChildProfileEntity>>((ref) {
  return ref.watch(childProfileRepositoryProvider).watchActiveProfiles();
});

final localeProvider =
    AsyncNotifierProvider<LocaleNotifier, String>(LocaleNotifier.new);

class LocaleNotifier extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    final stored = await ds.getValue(AppConstants.settingsKeyLocale);
    return stored ?? AppConstants.defaultLocale;
  }

  Future<void> setLocale(String code) async {
    final ds = ref.read(appSettingsLocalDataSourceProvider);
    await ds.setValue(AppConstants.settingsKeyLocale, code);
    state = AsyncData(code);
  }
}

final activeChildSessionProvider =
    StateProvider<ChildProfileEntity?>((ref) => null);
